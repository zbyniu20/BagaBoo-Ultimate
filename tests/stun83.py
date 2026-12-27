"""Test-only loopback STUN binding. Does not relay packets."""
import socket,struct,sys
s=socket.socket(socket.AF_INET,socket.SOCK_DGRAM)
s.bind(("127.0.0.1",int(sys.argv[1])))
while True:
    data,addr=s.recvfrom(1024)
    if len(data)<20 or data[:2]!=b'\0\1' or data[4:8]!=bytes.fromhex("2112a442"):continue
    print("binding",flush=True)
    ip=struct.unpack("!I",socket.inet_aton(addr[0]))[0]
    s.sendto(struct.pack("!HH",257,12)+data[4:20]+struct.pack("!HHHHI",32,8,1,addr[1]^0x2112,ip^0x2112a442),addr)
