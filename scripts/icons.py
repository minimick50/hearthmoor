# icons.py out id,id,… : their pictures side by side, twice the size
import sys; from PIL import Image
L=sys.argv[2].split(","); n=14; W=Image.new("RGB",(n*136,((len(L)+n-1)//n)*136),(198,82,48))
for i,x in enumerate(L): im=Image.open(f"/home/user/hearthmoor/assets/icons/{x}.png").convert("RGBA").resize((128,128),Image.LANCZOS); W.paste(im,((i%n)*136+4,(i//n)*136+4),im)
W.save(sys.argv[1])
