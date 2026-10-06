import serial

ser = serial.Serial("/dev/ttyUSB1", 115200)

x = input("Start")

ser.write(b"12345")

data = ser.read(5)
print(int(data))

ser.close()