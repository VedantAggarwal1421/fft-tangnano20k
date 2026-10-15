import serial

ser = serial.Serial("/dev/ttyUSB1", 115200)

x = input("Start")

ser.write(b"1234");

print("Written , awaiting output")

x = ser.read(4);
print(x)