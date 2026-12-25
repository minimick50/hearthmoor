from PIL import Image; import os,sys
S=sys.argv[1]+'/'; l=[S+n+'.png' for n in sys.argv[2].split(",") if os.path.exists(S+n+'.png')]; W=Image.new('RGB',(1920,320*((len(l)+5)//6)),(125,140,120))
for i,f in enumerate(l): im=Image.open(f).convert('RGBA').resize((310,310)); W.paste(im,(i%6*320+5,i//6*320+5),im)
W.save(sys.argv[1]+'.jpg',quality=88)
