"""Writes a skinned model file (GLB) that Godot can import."""
import json,struct,numpy as np

class Glb:
    def __init__(s): s.bin=b''; s.j=dict(asset={'version':'2.0','generator':'Cart Crash make_people'},bufferViews=[],accessors=[],images=[],textures=[],materials=[],meshes=[],nodes=[],samplers=[{'wrapS':10497,'wrapT':10497}])
    def view(s,data,target=None):
        s.bin+=b'\0'*(-len(s.bin)%4); v={'buffer':0,'byteOffset':len(s.bin),'byteLength':len(data)}
        if target: v['target']=target
        s.bin+=data; s.j['bufferViews'].append(v); return len(s.j['bufferViews'])-1
    def acc(s,a,kind,ct,target=None):
        a=np.ascontiguousarray(a); v=s.view(a.tobytes(),target)
        d={'bufferView':v,'componentType':ct,'count':a.shape[0],'type':kind}
        if ct==5126 and kind=='VEC3': d['min']=a.min(0).tolist(); d['max']=a.max(0).tolist()
        s.j['accessors'].append(d); return len(s.j['accessors'])-1
    def image(s,data,mime):
        s.j['images'].append({'bufferView':s.view(data),'mimeType':mime}); s.j['textures'].append({'source':len(s.j['images'])-1,'sampler':0}); return len(s.j['textures'])-1
    def save(s,path):
        s.bin+=b'\0'*(-len(s.bin)%4); s.j['buffers']=[{'byteLength':len(s.bin)}]
        s.j={k:v for k,v in s.j.items() if v!=[]}
        t=json.dumps(s.j,separators=(',',':')).encode(); t+=b' '*(-len(t)%4)
        with open(path,'wb') as f:
            f.write(struct.pack('<4sII',b'glTF',2,28+len(t)+len(s.bin))+struct.pack('<I4s',len(t),b'JSON')+t+struct.pack('<I4s',len(s.bin),b'BIN\0')+s.bin)
