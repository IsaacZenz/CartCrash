"""Shrinks the free textures for the game. Tintable ones are made pale, so a part's own colour shows."""
import os,sys,numpy as np
from PIL import Image,ImageDraw,ImageFilter
R=os.environ['ENVIROPACKS'].rstrip('/')+'/asset/'; E=os.environ['EZ_TREE'].rstrip('/')+'/src/'
out=sys.argv[1]+'/'
Image.MAX_IMAGE_PIXELS=None
def op(f,s=1024): return Image.open(f).convert('RGB').resize((s,s),Image.LANCZOS)
def save(im,n): im.save(out+n+'.jpg',quality=88)
def pale(im,level=.78,colour=.35,contrast=1.0):
    a=np.asarray(im).astype(float)/255; g=a.mean(2,keepdims=True)
    a=g+(a-g)*colour; m=a.mean((0,1)); a=(a/m-1)*contrast+1
    return Image.fromarray((np.clip(a*level,0,1)*255).astype('u1'))
def noise(n,cells,seed):
    r=np.random.default_rng(seed); s=np.zeros((n,n)); amp=1
    for c in cells:
        g=r.random((c,c)); g=np.pad(g,((1,2),(1,2)),mode='wrap')
        im=Image.fromarray((g*255).astype('u1')).resize(((c+3)*n//c,)*2,Image.BICUBIC); k=n//c
        s+=amp*np.asarray(im)[k:k+n,k:k+n]/255.; amp*=.55
    return (s-s.min())/(s.max()-s.min())
# ground
save(op(E+'app/public/grass.jpg'),'grass')
save(op(R+'forrest_ground_03_2k_jpg/forrest_ground_03_diff_2k.jpg'),'dirt')
save(op(R+'forrest_ground_03_2k_jpg/forrest_ground_03_nor_2k.jpg'),'dirt_normal')
save(op(R+'rock_05_2k_jpg/rock_05_diff_2k.jpg',512),'rock')
b=op(R+'bark_brown_02_2k_jpg/bark_brown_02_diff_2k.jpg'); save(pale(b,.42,.7),'bark'); save(op(R+'bark_brown_02_2k_jpg/bark_brown_02_nor_2k.jpg'),'bark_normal')
# tintable
w=op(R+'Wood027_2K-JPG/Wood027_2K_Color.jpg'); f=op(R+'WoodFloor041_2K-JPG/WoodFloor041_2K_Color.jpg')
wood=np.asarray(pale(w,.8,.25,1.5)).astype(float); stain=noise(1024,(4,8,32),3)[...,None]
wood=np.clip(wood*(.82+.3*stain),0,255).astype('u1'); save(Image.fromarray(wood),'wood')
save(op(R+'Wood027_2K-JPG/Wood027_2K_Normal.jpg'),'wood_normal')
m=np.asarray(pale(op(R+'Metal009_2K-JPG/Metal009_2K_Color.jpg'),.85,.2)).astype(float)
n=noise(1024,(4,8,16,64,128,256),5); n2=noise(1024,(16,64,256),6)[...,None]
rust=np.clip((n-.56)/.1,0,1)[...,None]; rc=np.array([118,62,32])*(.55+.9*n2)
save(Image.fromarray(np.clip(m*(1-rust*.9)+rc*rust*.9,0,255).astype('u1')),'metal')
rough=np.clip(95+rust[...,0]*140+n2[...,0]*40,0,255).astype('u1'); save(Image.fromarray(rough),'metal_rough')
p=np.full((1024,1024,3),215.)*(.86+.2*noise(1024,(4,16,128),8)[...,None]); chips=np.clip((noise(1024,(8,16,64,256),9)-.7)/.04,0,1)[...,None]
save(Image.fromarray(np.clip(p*(1-chips*.75)+np.array([90,75,60])*chips*.75,0,255).astype('u1')),'paint')
save(pale(op(R+'Fabric026_2K-JPG/Fabric026_2K_Color.jpg',512),.85,.1,.7),'fabric'); save(op(R+'Fabric026_2K-JPG/Fabric026_2K_Normal.jpg',512),'fabric_normal')
# plants
for a in ('pine','oak'): Image.open(E+f'lib/assets/leaves/{a}_color.png').convert('RGBA').resize((512,512),Image.LANCZOS).save(out+a+'_leaves.png',optimize=True)
S=1024; im=Image.new('RGBA',(S,S),(88,112,48,0)); d=ImageDraw.Draw(im); r=np.random.default_rng(4)
for i in range(130):
    x=S*(.12+.76*r.random()); h=S*(.45+.5*r.random()); lean=(r.random()-.5)*S*.45+(x-S/2)*.35; t=5+r.random()*7
    c=np.array([78,104,40])*(.65+.7*r.random())+np.array([45,30,0])*(r.random()<.25)
    L=[];Rr=[]
    for k in np.linspace(0,1,12):
        px=x+lean*k*k; py=S-h*k; L.append((px-t*(1-k),py)); Rr.append((px+t*(1-k),py))
    d.polygon(L+Rr[::-1],fill=tuple(int(v) for v in np.clip(c,0,255))+(255,))
im.resize((256,256),Image.LANCZOS).save(out+'grass_blades.png',optimize=True)
sky=Image.open(R+'backstops/abandoned_tank_farm_02.jpg').convert('RGB').resize((4096,2048),Image.LANCZOS)
sky.save(out+'sky.jpg',quality=90)
a=np.asarray(sky.resize((512,256))).astype(float).sum(2)[:128]; y,x=np.unravel_index(a.argmax(),a.shape); print('sun u,v',x/512,y/256)
