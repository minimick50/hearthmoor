import sys
from PIL import Image, ImageChops
a=Image.open(sys.argv[1]).convert("RGB"); b=Image.open(sys.argv[2]).convert("RGB")
if len(sys.argv)>3: box=tuple(int(x) for x in sys.argv[3].split(",")); a=a.crop(box); b=b.crop(box)
raw=ImageChops.difference(a,b).tobytes(); n=len(raw)//3
big=[max(raw[i*3:i*3+3]) for i in range(n)]
print("area",a.size,"| differ at all: %.2f%%"%(100*sum(1 for x in big if x)/n),"| by more than 2 of 255: %.4f%%"%(100*sum(1 for x in big if x>2)/n),"| by more than 8: %.4f%%"%(100*sum(1 for x in big if x>8)/n),"| biggest",max(big))
