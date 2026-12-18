import pefile,capstone,sys,struct,pathlib
dll=sys.argv[1]; rva=int(sys.argv[2],16); n=int(sys.argv[3],16) if len(sys.argv)>3 else 0x100
pe=pefile.PE(dll); base=pe.OPTIONAL_HEADER.ImageBase
data=pe.get_data(rva,n)
md=capstone.Cs(capstone.CS_ARCH_X86,capstone.CS_MODE_64);md.detail=True
for i in md.disasm(data,base+rva):
    print(f"{i.address:016x}: {i.mnemonic} {i.op_str}")
