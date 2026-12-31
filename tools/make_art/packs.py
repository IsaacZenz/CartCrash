"""Reads the data files in the ara3d-data npm package."""
import gzip,json,os,struct,numpy as np

# The assets folder of the unpacked ara3d-data package.
A=os.environ['ARA3D_DATA'].rstrip('/')+'/'
def load(f):
    d=gzip.decompress(open(A+f,'rb').read()); assert d[:4]==b'MHP1'
    n=struct.unpack('<I',d[4:8])[0]; h=json.loads(d[8:8+n]); base=8+n
    T={'Float32Array':'<f4','Uint32Array':'<u4','Uint16Array':'<u2','Int16Array':'<i2','Uint8Array':'u1'}
    return h['meta'],{a['name']:np.frombuffer(d,T[a['type']],a['length'],base+a['offset']) for a in h['arrays']}
