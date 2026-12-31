"""Shapes a body, fits clothes to it, and sits it down."""
import numpy as np
from packs import load

BASE, BASE_ARR = load('base.pack')
TARGETS, T = load('targets.pack')
SKIN_VERTS = 13380
PIECES = ['hips','chest','head','arm_l','hand_l','arm_r','hand_r','leg_l','foot_l','leg_r','foot_r']
PARENT = {'chest':'hips','head':'chest','arm_l':'chest','arm_r':'chest','hand_l':'arm_l','hand_r':'arm_r',
          'leg_l':'hips','leg_r':'hips','foot_l':'leg_l','foot_r':'leg_r'}

def piece_of(bone):
    side = '_l' if bone.endswith('.L') else '_r'
    for start, piece in (('upperarm','arm'),('lowerarm','hand'),('wrist','hand'),('metacarpal','hand'),('finger','hand'),
                         ('upperleg','leg'),('lowerleg','foot'),('foot','foot'),('toe','foot')):
        if bone.startswith(start): return piece+side
    if bone.startswith(('spine01','spine02','spine03','clavicle','shoulder','breast','neck01')): return 'chest'
    if bone.startswith(('root','pelvis','spine')): return 'hips'
    return 'head'

def body(shape):
    """Base vertices moved by {target name: amount}, in decimetres."""
    v = BASE_ARR['positions'].reshape(-1,3).astype(float).copy()
    for name, amount in shape.items():
        start, count, unit = TARGETS['targets'][name]
        s = slice(start, start+count)
        # Vertex numbers and distances are stored as steps from the one before.
        idx = np.cumsum(T['idx'][s].astype(np.int64)) % 65536
        d = [np.cumsum(T[a+'lo'][s].astype(np.uint16) | (T[a+'hi'][s].astype(np.uint16) << 8), dtype=np.uint16).astype(np.int16)*unit for a in 'xyz']
        v[idx] += np.stack(d,1)*amount
    return v

def skin_weights():
    names = [b['name'] for b in BASE['bones']]
    to = np.array([PIECES.index(piece_of(n)) for n in names])
    W = np.zeros((BASE['vertexCount'], len(PIECES)))
    off = BASE_ARR['wOff']
    rows = np.repeat(np.arange(len(off)-1), np.diff(off))
    np.add.at(W, (rows, to[BASE_ARR['wBone']]), BASE_ARR['wVal'])
    return W/np.maximum(W.sum(1,keepdims=True),1e-9)

def fit(pack, v, W):
    """Puts a garment, hair or eyes on the body. Returns its vertices and bone weights."""
    meta, a = pack
    refs = a['refs'].reshape(-1,3); w = a['weights'].reshape(-1,3)
    size = np.array([abs(v[i,k]-v[j,k])/d for k,(i,j,d) in enumerate(meta['scale'])])
    pos = (v[refs]*w[...,None]).sum(1) + a['offsets'].reshape(-1,3)*size
    pw = (W[refs]*np.clip(w,0,None)[...,None]).sum(1)
    return pos, pw/np.maximum(pw.sum(1,keepdims=True),1e-9)

def joint(v, name): return v[BASE['joints'][name+'____head']].mean(0)

def joints(v):
    j = {'hips':joint(v,'root'),'chest':joint(v,'spine03'),'head':joint(v,'neck02')}
    for s,S in (('_l','.L'),('_r','.R')):
        j['arm'+s]=joint(v,'upperarm01'+S); j['hand'+s]=joint(v,'lowerarm01'+S); j['wrist'+s]=joint(v,'wrist'+S)
        j['leg'+s]=joint(v,'upperleg01'+S); j['foot'+s]=joint(v,'lowerleg01'+S); j['ankle'+s]=joint(v,'foot'+S)
    return j

def turn(a, b):
    """The smallest rotation that points a along b."""
    a=a/np.linalg.norm(a); b=b/np.linalg.norm(b); c=np.cross(a,b); d=a@b
    K=np.array([[0,-c[2],c[1]],[c[2],0,-c[0]],[-c[1],c[0],0]])
    return np.eye(3)+K+K@K/(1+d)

def sit(j):
    """For each piece, how it turns from standing to sitting, and where its joint ends up."""
    F=np.array([0,0,-1.]); D=np.array([0,-1.,0])
    R={p:np.eye(3) for p in ('hips','chest','head')}
    for s in ('_l','_r'):
        out=-1 if s=='_l' else 1
        R['arm'+s]=turn(j['hand'+s]-j['arm'+s], D)
        R['hand'+s]=turn(R['arm'+s]@(j['wrist'+s]-j['hand'+s]), F)@R['arm'+s]
        R['leg'+s]=turn(j['foot'+s]-j['leg'+s], F)
        R['foot'+s]=turn(R['leg'+s]@(j['ankle'+s]-j['foot'+s]), D)@R['leg'+s]
    seat={'hips':j['hips']}
    for p in PIECES[1:]: seat[p]=seat[PARENT[p]]+R[PARENT[p]]@(j[p]-j[PARENT[p]])
    for s in ('_l','_r'):
        seat['wrist'+s]=seat['hand'+s]+R['hand'+s]@(j['wrist'+s]-j['hand'+s])
        seat['ankle'+s]=seat['foot'+s]+R['foot'+s]@(j['ankle'+s]-j['foot'+s])
    return R, seat
