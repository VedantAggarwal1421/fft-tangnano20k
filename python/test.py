import serial

ser = serial.Serial("/dev/ttyUSB1", 115200)

x = input("Start")

for i in range(4):
    print(f"Continue {i} :")
    input()
    ser.write(b"123")

print("FINAL")
input()
ser.write(b"123")

ser.close()