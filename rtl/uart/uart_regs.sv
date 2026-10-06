module uart_regs (
    // System
    input logic clk,
    input logic rst,

    // Top level register interface
    input  logic       req,
    input  logic       we,
    input  logic [2:0] addr,
    input  logic [7:0] wdata,
    output logic [7:0] rdata,
    output logic       ready,

    // Interrupt
    output logic irq,

    // Configuration
    output logic dma_mode,
    output logic [15:0] baud_divisor,  //Baud rate divisor

    output logic [1:0] data_bits,
    output logic       stop_bits,
    output logic       parity_enable,
    output logic       parity_even,
    output logic       parity_stick,

    output logic break_enable,
    output logic loopback_enable,

    // FIFO configuration
    output logic       fifo_enable,
    output logic [1:0] rx_trigger,

    //Tx Interface
    output logic       tx_fifo_valid,
    input  logic       tx_fifo_ready,
    output logic [7:0] tx_fifo_data,

    //Rx Interface
    input  logic       rx_fifo_valid,
    input  logic [7:0] rx_fifo_data,
    output logic       rx_fifo_ready,

    //FIFO Commands
    output logic rx_fifo_reset,
    output logic tx_fifo_reset,

    //Status
    input logic tx_full,
    input logic tx_empty,
    input logic tx_holding_empty,

    input logic rx_empty,
    input logic rx_overrun,

    input logic rx_parity_error,
    input logic rx_framing_error,
    input logic rx_break,
    input logic rx_fifo_error,

    //Events
    input  logic rx_data_available,
    input  logic rx_timeout,
    output logic lsr_read,

    //Modem Control
    input logic cts,
    input logic dsr,
    input logic ri,
    input logic dcd,

    output logic dtr,
    output logic rts
);

    //Registers
    typedef enum logic [2:0] {
        DLL,
        DLM,
        FCR,
        LCR,
        MCR,
        LSR,
        MSR,
        SCR
    } uart_registers_t;

    logic [7:0] uart_registers[0:7];
    logic [7:0] ier_reg;
    logic [7:0] iir_reg;

    logic dlab;
    logic read_req;
    logic write_req;

    assign read_req = req && !we;
    assign write_req = req && we;

    assign tx_fifo_valid = write_req && !dlab && (addr == DLL);
    assign tx_fifo_data = wdata;

    assign rx_fifo_ready = read_req && !dlab && (addr == DLL);

    assign lsr_read = read_req && ready && (addr == LSR);

    //Read Data Mux
    always_comb begin
        rdata = 8'd0;

        case (addr)
            DLL: begin
                if (dlab) rdata = uart_registers[DLL];
                else rdata = rx_fifo_data;
            end
            DLM: begin
                if (dlab) rdata = uart_registers[DLM];
                else rdata = ier_reg;
            end
            FCR: rdata = iir_reg;
            default: rdata = uart_registers[addr];
        endcase
    end

    //Ready Mux
    always_comb begin
        ready = 1'b0;
        //Ideally ready = req , software should check before reading/writing , current conditions exist for debugging.
        if (req) begin
            if (write_req && !dlab && addr == DLL)  //THR Write 
                ready = tx_fifo_ready;
            else if (read_req && !dlab && addr == DLL)  //RBR Read
                ready = rx_fifo_valid;
            else ready = 1'b1;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (int i = 0; i < 5; i++) begin
                uart_registers[i] <= '0;
            end

            //Intializing Uart , Ideally Done by software.
            uart_registers[DLL] <= 8'h0F;  //Setting Baud divisor to 15 (115200 Baud rate at 27Mhz Clock)
            uart_registers[FCR] <= 8'h01;  //8N1 Config
            uart_registers[LCR] <= 8'h03;  //Enabling Fifos
            ier_reg <= 8'h01;  //Enabling interrupt for data available
        end else if (write_req && ready) begin
            case (addr)
                DLL: begin
                    if (dlab) uart_registers[DLL] <= wdata;
                end

                DLM: begin
                    if (dlab) uart_registers[DLM] <= wdata;
                    else ier_reg <= wdata;
                end
                FCR: uart_registers[FCR] <= wdata;
                LCR: uart_registers[LCR] <= wdata;
                MCR: uart_registers[MCR] <= wdata;
                SCR: uart_registers[SCR] <= wdata;
            endcase
        end
    end

    //Modem Status Stuff
    logic eff_cts;
    logic eff_dsr;
    logic eff_ri;
    logic eff_dcd;

    assign eff_cts = loopback_enable ? uart_registers[MCR][1] : cts;
    assign eff_dsr = loopback_enable ? uart_registers[MCR][0] : dsr;
    assign eff_ri  = loopback_enable ? uart_registers[MCR][2] : ri;
    assign eff_dcd = loopback_enable ? uart_registers[MCR][3] : dcd;

    logic prev_cts, del_cts;
    logic prev_dsr, del_dsr;
    logic prev_ri, trail_ri;
    logic prev_dcd, del_dcd;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            prev_cts <= 1'b0;
            prev_dsr <= 1'b0;
            prev_ri  <= 1'b0;
            prev_dcd <= 1'b0;
        end else begin
            prev_cts <= eff_cts;
            prev_dsr <= eff_dsr;
            prev_ri  <= eff_ri;
            prev_dcd <= eff_dcd;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            del_cts  <= 1'b0;
            del_dsr  <= 1'b0;
            trail_ri <= 1'b0;
            del_dcd  <= 1'b0;
        end else begin
            if (read_req && ready && addr == MSR) begin
                del_cts  <= 1'b0;
                del_dsr  <= 1'b0;
                trail_ri <= 1'b0;
                del_dcd  <= 1'b0;
            end

            if (prev_cts != eff_cts) del_cts <= 1'b1;
            if (prev_dsr != eff_dsr) del_dsr <= 1'b1;
            if (prev_ri && !eff_ri) trail_ri <= 1'b1;
            if (prev_dcd != eff_dcd) del_dcd <= 1'b1;
        end
    end

    logic modem_status_event;
    assign modem_status_event = del_cts || del_dsr || trail_ri || del_dcd;


    //Interrupt Logic
    logic rx_data_irq;
    logic rx_timeout_irq;
    logic tx_empty_irq;
    logic line_status_irq;
    logic modem_status_irq;

    assign rx_data_irq = rx_data_available && ier_reg[0];
    assign rx_timeout_irq = rx_timeout && ier_reg[0];
    assign tx_empty_irq = tx_holding_empty && ier_reg[1];
    assign line_status_irq = (rx_overrun || rx_parity_error || rx_framing_error || rx_break) && ier_reg[2];
    assign modem_status_irq = modem_status_event && ier_reg[3];

    assign irq = ~iir_reg[0];

    always_comb begin
        iir_reg = 8'h01;  //IIR Reg[0] = 1 => Interrupt not pending

        //Fifo Status
        if (fifo_enable) iir_reg[7:6] = 2'b11;
        else iir_reg[7:6] = 2'b00;

        if (line_status_irq) begin
            iir_reg[0]   = 1'b0;
            iir_reg[3:1] = 3'b011;
        end else if (rx_data_irq) begin
            iir_reg[0]   = 1'b0;
            iir_reg[3:1] = 3'b010;
        end else if (rx_timeout_irq) begin
            iir_reg[0]   = 1'b0;
            iir_reg[3:1] = 3'b110;
        end else if (tx_empty_irq) begin
            iir_reg[0]   = 1'b0;
            iir_reg[3:1] = 3'b001;
        end else if (modem_status_irq) begin
            iir_reg[0]   = 1'b0;
            iir_reg[3:1] = 3'b000;
        end else iir_reg = 1'b1;
    end

    //Register Mappings
    assign baud_divisor           = {uart_registers[DLM], uart_registers[DLL]};

    //FCR
    assign fifo_enable            = uart_registers[FCR][0];
    assign rx_fifo_reset          = write_req && (addr == FCR) && wdata[1];  //Pulse
    assign tx_fifo_reset          = write_req && (addr == FCR) && wdata[2];  //Pulse
    assign dma_mode               = uart_registers[FCR][3];
    assign rx_trigger             = uart_registers[FCR][7:6];
    //LCR
    assign data_bits[0]           = uart_registers[LCR][0];
    assign data_bits[1]           = uart_registers[LCR][1];
    assign stop_bits              = uart_registers[LCR][2];
    assign parity_enable          = uart_registers[LCR][3];
    assign parity_even            = uart_registers[LCR][4];
    assign parity_stick           = uart_registers[LCR][5];
    assign break_enable           = uart_registers[LCR][6];
    assign dlab                   = uart_registers[LCR][7];
    //MCR
    assign dtr                    = uart_registers[MCR][0];
    assign rts                    = uart_registers[MCR][1];
    assign loopback_enable        = uart_registers[MCR][4];
    //LSR
    assign uart_registers[LSR][0] = !rx_empty;
    assign uart_registers[LSR][1] = rx_overrun;
    assign uart_registers[LSR][2] = rx_parity_error;
    assign uart_registers[LSR][3] = rx_framing_error;
    assign uart_registers[LSR][4] = rx_break;
    assign uart_registers[LSR][5] = tx_holding_empty;
    assign uart_registers[LSR][6] = tx_empty;
    assign uart_registers[LSR][7] = rx_fifo_error;
    //MSR
    assign uart_registers[MSR][0] = del_cts;
    assign uart_registers[MSR][1] = del_dsr;
    assign uart_registers[MSR][2] = trail_ri;
    assign uart_registers[MSR][3] = del_dcd;
    assign uart_registers[MSR][4] = eff_cts;
    assign uart_registers[MSR][5] = eff_dsr;
    assign uart_registers[MSR][6] = eff_ri;
    assign uart_registers[MSR][7] = eff_dcd;

endmodule
