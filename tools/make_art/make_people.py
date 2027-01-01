"""Builds the game's people from MakeHuman's public-domain (CC0) data.

Run it only to change someone or add a new one: python3 make_people.py <output folder> [names]
"""
import io,json,sys,numpy as np
from PIL import Image
import shape
from packs import A,load
from glb import Glb

CATALOG=json.load(open(A+'catalog.json'))
UNIVERSAL='macrodetails/universal-%s-%s'
def macro(sex,age,folk,build='averagemuscle-averageweight',**more):
    d={'macrodetails/%s-%s-%s'%(folk,sex,age):1.0,UNIVERSAL%(sex+'-'+age,build):1.0}
    d.update({k.replace('__','/').replace('_','-'):v for k,v in more.items()}); return d

BLUE=(52,104,190); RED=(196,48,42); OWN=(255,255,255)
# cloth: tint for the top. jeans: parts of the texture that keep their own colour (left,top,right,bottom).
PEOPLE={
 # The six that players choose from. Crew.PLAYABLE lists them.
 'hank':dict(shape=macro('male','old','caucasian','averagemuscle-maxweight'),height=1.80,skin='middleage_caucasian_male',eyes='blue',brow='eyebrow006',
    hair='short03',outfit='male_casualsuit05',shoes='shoes02',cloth=OWN,whole=True),
 'june':dict(shape=macro('female','young','asian'),height=1.66,skin='young_asian_female',eyes='darkbrown',brow='eyebrow010',
    hair='ponytail01',outfit='female_casualsuit01',shoes='shoes04',cloth=(236,168,38),jeans=(0,.42,.73,1),logo=(.66,.1,.86,.28)),
 'otis':dict(shape=macro('male','young','african','averagemuscle-minweight'),height=1.86,skin='young_african_male',eyes='brown',brow='eyebrow001',
    hair='afro01',outfit='toigo_suit_with_jacket_and_bowtie',shoes='shoes02',cloth=OWN,whole=True),
 'dolores':dict(shape=macro('female','old','caucasian'),height=1.60,skin='old_caucasian_female',eyes='green',brow='eyebrow010',
    hair='bob02',outfit='toigo_cut_out_dress',shoes='shoes04',cloth=OWN,whole=True),
 'gus':dict(shape=macro('male','young','asian','maxmuscle-maxweight'),height=1.76,skin='middleage_asian_male',eyes='darkbrown',brow='eyebrow001',
    hair='short02',outfit='wdg_mycenaean_tunic',shoes='shoes03',cloth=OWN,whole=True),
 'mabel':dict(shape=macro('female','young','african'),height=1.73,skin='middleage_african_female',eyes='brown',brow='eyebrow010',
    hair='toigo_curled_under_bob',outfit='aethelraed_flapper_dress',shoes='shoes04',cloth=OWN,whole=True),
 'driver_red':dict(shape=macro('female','young','african'),height=1.70,skin='young_african_female',eyes='brown',brow='eyebrow010',
    hair='ponytail01',outfit='female_casualsuit01',shoes='shoes04',cloth=RED,jeans=(0,.42,.73,1),logo=(.66,.1,.86,.28)),
 'passenger_red':dict(shape=macro('male','young','caucasian'),height=1.82,skin='middleage_caucasian_male',eyes='green',brow='eyebrow006',
    hair='short03',outfit='male_casualsuit02',shoes='shoes01',cloth=RED,jeans=(0,.4,.77,1),logo=(.48,.08,.64,.25)),
 'shopkeeper':dict(shape=macro('male','old','caucasian'),height=1.74,skin='old_caucasian_male',eyes='brown',brow='eyebrow008',
    hair='short04',outfit='male_worksuit01',shoes='shoes02',cloth=OWN,whole=True),
 'gearkeeper':dict(shape=macro('female','old','african','averagemuscle-averageweight'),height=1.72,skin='middleage_african_female',eyes='brown',brow='eyebrow001',
    hair='braid01',outfit='female_sportsuit01',shoes='shoes05',cloth=OWN,whole=True),
 'little_blue':dict(shape=macro('male','old','caucasian'),height=1.70,skin='old_caucasian_male',eyes='blue',brow='eyebrow008',
    hair='short04',outfit='toigo_suit_with_dinner_jacket',shoes='shoes02',cloth=BLUE,whole=True),
 'little_red':dict(shape=macro('male','old','asian'),height=1.70,skin='old_asian_male',eyes='darkbrown',brow='eyebrow006',
    hair='short01',outfit='toigo_suit_with_dinner_jacket',shoes='shoes02',cloth=RED,whole=True),
}
# The kinds of rivals. RivalKind files in rivals/kinds list them. paint: colour for the top, second colour
# for stripes, stripes per picture, colour for the trousers. shade: darkens or tints the outfit as it is.
SHIRT=dict(jeans=(0,.4,.77,1),logo=(.48,.08,.64,.25)); WOMANS=dict(jeans=(0,.42,.73,1),logo=(.66,.1,.86,.28))
WHITE=(236,234,226); BLACK=(38,38,42); HIVIS=(255,112,20); LIME=(196,232,40); SILVER=(214,218,220)
RIVALS={
 'police_1':dict(shape=macro('male','old','caucasian','averagemuscle-maxweight'),height=1.82,skin='middleage_caucasian_male',eyes='blue',brow='eyebrow008',
    hair='short04',outfit='toigo_male_double-breasted_suit',shoes='shoes02',shade=(.34,.36,.5)),
 'police_2':dict(shape=macro('female','young','african'),height=1.72,skin='young_african_female',eyes='brown',brow='eyebrow010',
    hair='bob01',outfit='toigo_female_double-breasted_suit',shoes='shoes02',shade=(.34,.42,.62)),
 'granny_1':dict(shape=macro('female','old','caucasian'),height=1.55,skin='old_caucasian_female',eyes='blue',brow='eyebrow010',
    hair='rehmanpolanski_hair_bun_brown',grey=True,outfit='toigo_dress_with_tiered_skirt',shoes='shoes04',shade=(1,1,1)),
 'granny_2':dict(shape=macro('female','old','african','averagemuscle-maxweight'),height=1.52,skin='old_african_female',eyes='brown',brow='eyebrow010',
    hair='toigo_curled_under_bob',grey=True,outfit='toigo_dress_with_tiered_skirt',shoes='shoes04',shade=(.62,.72,1)),
 'businessman_1':dict(shape=macro('male','young','caucasian'),height=1.84,skin='middleage_caucasian_male',eyes='green',brow='eyebrow006',
    hair='short02',outfit='male_elegantsuit01',shoes='shoes02',shade=(1.5,1.5,1.6)),
 'businessman_2':dict(shape=macro('female','young','asian'),height=1.70,skin='middleage_asian_female',eyes='darkbrown',brow='eyebrow010',
    hair='toigo_blunt_bob',outfit='toigo_female_double-breasted_suit',shoes='shoes02',shade=(.6,.6,.62)),
 'builder_1':dict(shape=macro('male','old','african','maxmuscle-averageweight'),height=1.86,skin='middleage_african_male',eyes='brown',brow='eyebrow001',
    hair='short03',outfit='male_casualsuit04',shoes='shoes01',paint=(HIVIS,SILVER,6,None),**SHIRT),
 'builder_2':dict(shape=macro('female','young','caucasian'),height=1.72,skin='middleage_caucasian_female',eyes='green',brow='eyebrow010',
    hair='braid01',outfit='female_casualsuit01',shoes='shoes01',paint=(LIME,SILVER,6,None),**WOMANS),
 'farmer_1':dict(shape=macro('male','old','caucasian','averagemuscle-maxweight'),height=1.78,skin='old_caucasian_male',eyes='blue',brow='eyebrow008',
    hair='short01',outfit='male_worksuit01',shoes='shoes01',shade=(.75,.75,.8)),
 'farmer_2':dict(shape=macro('male','young','asian'),height=1.75,skin='young_asian_male',eyes='brown',brow='eyebrow006',
    hair='short02',outfit='male_casualsuit03',shoes='shoes01',shade=(1.1,1,1)),
 'pirate_1':dict(shape=macro('male','old','caucasian'),height=1.80,skin='middleage_caucasian_male',eyes='green',brow='eyebrow001',
    hair='long01',outfit='male_casualsuit02',shoes='shoes02',paint=(WHITE,(178,36,34),14,(62,48,40)),**SHIRT),
 'pirate_2':dict(shape=macro('female','young','african'),height=1.70,skin='middleage_african_female',eyes='brown',brow='eyebrow010',
    hair='braid01',outfit='female_casualsuit01',shoes='shoes02',paint=(WHITE,(36,52,110),14,(48,42,44)),**WOMANS),
 'prisoner_1':dict(shape=macro('male','young','caucasian','averagemuscle-minweight'),height=1.80,skin='young_caucasian_male',eyes='brown',brow='eyebrow006',
    hair='short01',outfit='male_casualsuit02',shoes='shoes03',paint=(WHITE,BLACK,11,WHITE),**SHIRT),
 'prisoner_2':dict(shape=macro('female','young','asian'),height=1.66,skin='young_asian_female',eyes='darkbrown',brow='eyebrow010',
    hair='bob02',outfit='female_casualsuit01',shoes='shoes03',paint=(WHITE,BLACK,11,WHITE),**WOMANS),
 'trooper_1':dict(shape=macro('male','young','caucasian'),height=1.80,skin='middleage_caucasian_male',eyes='green',brow='eyebrow006',
    hair='short01',outfit='male_casualsuit02',shoes='shoes02',paint=((58,62,82),(58,62,82),1,(58,62,82)),**SHIRT),
}
PEOPLE.update(RIVALS)

def item(kind,id): return next(x for x in CATALOG[kind] if x['id']==id)
def picture(name,size): return Image.open(A+'textures/'+name).convert('RGBA').resize((size,size),Image.LANCZOS)

def cloth_picture(p,out):
    own=picture(out['diffuse'],1024).convert('RGB'); tint=np.array(p.get('cloth',OWN))/255.0
    a=np.asarray(own).astype(float)/255
    if 'shade' in p: a=a*np.array(p['shade'])
    elif 'paint' in p: a=painted(p,a,np.asarray(picture(out['solid'],1024).convert('RGB')).astype(float)/255)
    elif p.get('whole'):
        # A white jacket takes the team colour, dark trousers and gold trim stay as they are.
        light=a.min(2,keepdims=True); white=np.clip((light-.55)/.2,0,1)
        a=a*(1-white)+a*tint*white
    else:
        grey=np.asarray(picture(out['solid'],1024).convert('RGB')).astype(float)/255; grey=grey/np.median(grey[:380])
        l,t,r,b=[int(k*1024) for k in p['logo']]; patch=grey[t:b,l:r]
        grey[t:b,l:r]=np.median(patch,axis=(0,1))+(np.random.default_rng(1).normal(0,.008,patch.shape[:2]))[...,None]
        c=np.clip(grey*tint*1.05,0,1); l,t,r,b=[int(k*1024) for k in p['jeans']]
        c[t:b,l:r]=a[t:b,l:r]; a=c
    return Image.fromarray((np.clip(a,0,1)*255).astype('u1'))

def hair_picture(p,m):
    pic=np.asarray(picture(m['diffuse'],512 if p in RIVALS.values() else 1024)).astype(float)
    if p.get('grey'):
        light=pic[...,:3].mean(2,keepdims=True); pic=np.concatenate([np.clip(light*.45+140,0,235).repeat(3,2),pic[...,3:]],2)
    return Image.fromarray(pic.astype('u1'))

def painted(p,a,grey):
    """Stripes for the top. The trousers get the same stripes when the first colour is theirs too."""
    top,second,count,legs=p['paint']; grey=grey/np.median(grey[:380])
    l,t,r,b=[int(k*1024) for k in p['logo']]; grey[t:b,l:r]=np.median(grey[t:b,l:r],axis=(0,1))
    rows=(np.arange(1024)*count*2//1024)%2; rows=rows[:,None,None]
    # The women's shirt lies on its side in the picture.
    way=rows.transpose(1,0,2) if p['jeans'][1]==WOMANS['jeans'][1] else rows
    c=grey*np.where(way,np.array(second),np.array(top))/255
    l,t,r,b=[int(k*1024) for k in p['jeans']]; jeans=a[t:b,l:r].copy()
    # The cloth doesn't quite reach its edges, and the paper behind it would show as holes.
    hem=np.arange(t,b)[:,None]>.9*1024
    jeans[hem&(np.ptp(jeans,axis=2)<.13)&(jeans.mean(2)>.55)]=np.median(jeans[jeans.mean(2)<.6],axis=0)
    if legs:
        cloth=jeans.mean(2,keepdims=True); cloth=.55+.45*cloth/np.median(cloth)
        jeans=cloth*(np.where(rows[t:b],np.array(second),np.array(legs)) if legs==top else np.array(legs))/255
    c[t:b,l:r]=jeans
    return c

def squares(a,name):
    """Some clothes have triangles too. They become squares with two corners in the same place."""
    sizes=a['faceSizes'].astype(int); first=np.cumsum(sizes)-sizes
    return a[name][first[:,None]+np.minimum(np.arange(4),sizes[:,None]-1)]

def mesh_part(pos,W,q,u,uvs):
    """Splits shared corners by texture position, and makes triangles and smooth normals."""
    tri=np.concatenate([q[:,[0,1,2]],q[:,[0,2,3]]]); tu=np.concatenate([u[:,[0,1,2]],u[:,[0,2,3]]])
    ok=(tri[:,0]!=tri[:,1])&(tri[:,1]!=tri[:,2])&(tri[:,0]!=tri[:,2]); tri=tri[ok]; tu=tu[ok]
    n=np.cross(pos[tri[:,1]]-pos[tri[:,0]],pos[tri[:,2]]-pos[tri[:,0]]); N=np.zeros_like(pos)
    for c in range(3): np.add.at(N,tri[:,c],n)
    N/=np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)
    key,inv=np.unique(np.stack([tri.ravel(),tu.ravel()],1),axis=0,return_inverse=True)
    v=key[:,0]; uv=uvs.reshape(-1,2)[key[:,1]].copy(); uv[:,1]=1-uv[:,1]
    order=np.argsort(-W[v],1)[:,:4]; w=np.take_along_axis(W[v],order,1); w/=w.sum(1,keepdims=True)
    return dict(pos=pos[v],nrm=N[v],uv=uv,j=order.astype('u1'),w=w.astype('f4'),idx=inv.reshape(-1).astype('u4'))

def build(name,p,folder):
    v=shape.body(p['shape']); W=shape.skin_weights()
    skin=v[:shape.SKIN_VERTS]; scale=p['height']/(skin[:,1].max()-skin[:,1].min())
    parts=[]; hidden=np.zeros(len(v),bool)
    def add(file,mat,pic,mime,quality=88,cut=False,hide=False,rough=.8,both=False):
        meta,a=load(file); pos,pw=shape.fit((meta,a),v,W)
        q=squares(a,'faceVerts'); u=squares(a,'faceUVs')
        if hide: hidden[a['deleteVerts']]=True
        parts.append((mat,mesh_part(pos,pw,q,u,a['uvs']),pic,mime,cut,rough,both))
    o=item('outfits',p['outfit']); add(o['file'],'clothes',cloth_picture(p,o['material']),'jpeg',hide=True,rough=.9,both=True)
    s=item('shoes',p['shoes']); add(s['file'],'shoes',picture(s['material']['diffuse'],512).convert('RGB'),'jpeg',hide=True,rough=.6)
    h=item('hair',p['hair']); add(h['file'],'hair',hair_picture(p,h['material']),'png',cut=True,rough=.7,both=True)
    b=item('eyebrows',p['brow']); add(b['file'],'brows',picture(b['material']['diffuse'],256),'png',cut=True,both=True)
    e=item('eyes',p['eyes']); add('proxies/eyes_low-poly.pack','eyes',picture(e['material']['diffuse'],256).convert('RGB'),'jpeg',rough=.15)
    q=shape.BASE_ARR['faceVerts'].reshape(-1,4); u=shape.BASE_ARR['faceUVs'].reshape(-1,4)
    keep=(q<shape.SKIN_VERTS).all(1)&~hidden[q].any(1)
    k=item('skins',p['skin'])
    parts.insert(0,('skin',mesh_part(v,W,q[keep],u[keep],shape.BASE_ARR['uvs']),picture(k['material']['diffuse'],768 if name in RIVALS else 1024).convert('RGB'),'jpeg',False,.55,False))

    turn=np.diag([-1.,1.,-1.])*scale   # metres, facing -Z
    J=shape.joints(v); J={a:turn@b for a,b in J.items()}; R,seat=shape.sit(J); origin=seat['hips'].copy()
    seat={a:b-origin for a,b in seat.items()}
    g=Glb(); n=len(shape.PIECES)
    for i,pc in enumerate(shape.PIECES):
        par=shape.PARENT.get(pc); at=seat[pc]-(seat[par] if par else 0)
        g.j['nodes'].append({'name':pc,'translation':at.tolist(),'children':[shape.PIECES.index(c) for c in shape.PIECES if shape.PARENT.get(c)==pc]})
    for nd in g.j['nodes']:
        if not nd['children']: del nd['children']
    ibm=[]
    for pc in shape.PIECES:
        m=np.eye(4); m[:3,:3]=R[pc]; m[:3,3]=-R[pc]@J[pc]; ibm.append(m.T)
    prims=[]
    for mat,m,pic,mime,cut,rough,both in parts:
        buf=io.BytesIO(); pic.save(buf,mime.upper(),**({'quality':88} if mime=='jpeg' else {'optimize':True}))
        mt={'name':mat,'pbrMetallicRoughness':{'baseColorTexture':{'index':g.image(buf.getvalue(),'image/'+mime)},'metallicFactor':0,'roughnessFactor':rough},'doubleSided':both}
        if cut: mt.update(alphaMode='MASK',alphaCutoff=.4)
        g.j['materials'].append(mt)
        prims.append({'attributes':{'POSITION':g.acc((m['pos']@turn.T).astype('f4'),'VEC3',5126,34962),'NORMAL':g.acc((m['nrm']@(turn/scale).T).astype('f4'),'VEC3',5126,34962),
          'TEXCOORD_0':g.acc(m['uv'].astype('f4'),'VEC2',5126,34962),'JOINTS_0':g.acc(m['j'],'VEC4',5121,34962),'WEIGHTS_0':g.acc(m['w'],'VEC4',5126,34962)},
          'indices':g.acc(m['idx'],'SCALAR',5125,34963),'material':len(g.j['materials'])-1})
    g.j['meshes'].append({'name':'body','primitives':prims})
    g.j['skins']=[{'joints':list(range(n)),'skeleton':0,'inverseBindMatrices':g.acc(np.array(ibm).astype('f4'),'MAT4',5126)}]
    g.j['nodes'].append({'name':'person','mesh':0,'skin':0}); g.j['scenes']=[{'nodes':[0,n]}]; g.j['scene']=0
    g.save(folder+'/'+name+'.glb')
    top=(turn@skin[skin[:,1].argmax()]-J['head'])
    print(name,'triangles',sum(len(m['idx'])//3 for _,m,*_ in parts),'top of head above neck',top.round(3).tolist())
    print('  ',{a:b.round(3).tolist() for a,b in seat.items() if not a.endswith('_r')})

if __name__=='__main__':
    for name in sys.argv[2:] or PEOPLE: build(name,PEOPLE[name],sys.argv[1])
