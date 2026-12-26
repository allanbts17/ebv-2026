"""Genera los paisajes panorámicos de los mapas (assets/mapa/panoramas/).

Cada extensión (assets/mapa/extensiones/) es un redibujo más ancho de su mapa: el mismo contenido,
pero desplazado y con otra escala. Este script la alinea con el mapa (puntos en común y flujo
óptico), busca una unión sinuosa dentro de los `BAND` píxeles del borde, iguala el color y tapa
con arbustos y rocas del propio arte las esquinas inferiores sin dibujo. El centro es el mapa
original, sin cambios. También genera la máscara de agua de los panoramas con río o laguna.

No modifica ni los mapas ni las extensiones. Necesita: pip install numpy scipy opencv-python-headless pillow
Uso, desde la raíz: python tools/generar_panoramas.py [mapa ...]   (p. ej. mapa-valle-aguas)
"""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import cv2
import numpy as np
from PIL import Image
from scipy.interpolate import RBFInterpolator

ROOT = Path(__file__).resolve().parent.parent / "assets" / "mapa"
MAPS = ["general", "campamento-base", "valle-aguas", "cumbre-piedra", "oasis-escondido", "santuario"]
WATER = {"valle-aguas": "valle", "oasis-escondido": "oasis"}
# Panorama, borde izquierdo del mapa dentro de él y ancho del mapa.
W, H, X0, CW = 2016, 1344, 630, 756
# Zona del borde del mapa en la que puede ir la unión. El juego funde el mapa justo después
# (ImageBoard.SEAM_BAND, que debe ser mayor).
BAND = 130
# Esquinas en las que, desde esa altura, la unión va por el mismo borde del mapa.
EDGE = {("valle-aguas", "L"): 1130, ("cumbre-piedra", "L"): 1120, ("oasis-escondido", "L"): 1190,
        ("oasis-escondido", "R"): 1190, ("santuario", "L"): 1180}


def rd(path):
    return cv2.imdecode(np.fromfile(str(path), np.uint8), cv2.IMREAD_COLOR)


def save(path, bgr, **options):
    path.parent.mkdir(exist_ok=True)
    Image.fromarray(cv2.cvtColor(bgr, cv2.COLOR_BGR2RGB)).save(path, "WEBP", method=6, **options)


def save_water_mask(n, out):
    """R, ríos y lagunas; G, cascadas: la máscara del mapa más el agua turquesa de los lados."""
    core = rd(ROOT / "ambiente" / f"mascara-agua-{WATER[n]}.webp")
    b, g, r = (out[..., i].astype(int) for i in range(3))
    blue = ((b - r > 70) & (g > 90) & (b > 110)).astype(np.uint8)
    blue = cv2.morphologyEx(blue, cv2.MORPH_CLOSE, np.ones((9, 9)))
    count, labels, stats, _ = cv2.connectedComponentsWithStats(blue)
    for i in range(1, count):
        if stats[i, 4] < 1500 or stats[i, 1] < 60:
            blue[labels == i] = 0
    mask = np.zeros_like(out)
    mask[..., 2] = cv2.GaussianBlur(cv2.erode(blue, np.ones((3, 3))) * 255, (0, 0), 1.2)
    mask[:, X0 + BAND:X0 + CW - BAND] = core[:, BAND:CW - BAND]
    save(ROOT / "panoramas" / f"mascara-agua-{WATER[n]}.webp", mask, lossless=True)


def bake(n):
    cv2.setNumThreads(2)
    A = rd(ROOT / f"mapa-{n}.webp")
    B = cv2.resize(rd(ROOT / "extensiones" / f"mapa-{n}.webp"), (W, H), interpolation=cv2.INTER_CUBIC)
    # puntos en común entre el mapa y su extensión
    s=cv2.SIFT_create(12000,contrastThreshold=0.015)
    ka,da=s.detectAndCompute(A,None);kb,db=s.detectAndCompute(B,None)
    m=cv2.BFMatcher().knnMatch(da,db,k=2)
    P=[];Q=[]
    for a,b in m:
        if a.distance<0.78*b.distance:
            p=np.array(ka[a.queryIdx].pt);q=np.array(kb[a.trainIdx].pt)
            if abs(q[1]-p[1])<170 and abs(q[0]-630-p[0])<230: P.append(p);Q.append(q)
    P=np.array(P);Q=np.array(Q)
    P,i=np.unique(P.round(),axis=0,return_index=True);Q=Q[i]
    # consistencia local iterativa
    for it in range(6):
        D=Q-P;d=np.linalg.norm(P[:,None]-P[None],axis=2)
        idx=np.argsort(d,1)[:,1:10];med=np.median(D[idx],1)
        k=np.linalg.norm(D-med,axis=1)<(40 if it<2 else 16)
        P,Q=P[k],Q[k]
    D=Q-P-[X0,0]
    f=RBFInterpolator(P,D,neighbors=60,smoothing=300,kernel='thin_plate_spline',degree=1)
    gx,gy=np.meshgrid(np.arange(0,CW+1,12.),np.arange(0,H+1,12.))
    G=f(np.c_[gx.ravel(),gy.ravel()]).reshape(*gx.shape,2).astype(np.float32)
    G=cv2.GaussianBlur(G,(0,0),1.5)
    D=cv2.resize(G,(CW,H),interpolation=cv2.INTER_CUBIC)
    yy,xx=np.mgrid[0:H,0:CW].astype(np.float32)
    def warp(D): return cv2.remap(B,xx+X0+D[...,0],yy+D[...,1],cv2.INTER_CUBIC,borderMode=cv2.BORDER_REFLECT)
    # refinado fino con flujo óptico
    g=lambda i:cv2.cvtColor(i,cv2.COLOR_BGR2GRAY)
    dis=cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_MEDIUM)
    for _ in range(2):
        fl=np.clip(dis.calc(g(A),g(warp(D)),None),-14,14)
        fl=cv2.GaussianBlur(cv2.medianBlur(fl,5),(0,0),7)
        D=D+fl
    # el paisaje original no tiene lo que caería bajo su borde: se comprime al final
    def squash(sy):
        lim=H-1.; k=lim-170
        over=sy.max(axis=0,keepdims=True)
        t=np.clip((sy-k)/np.maximum(over-k,1),0,1); return np.where((sy>k)&(over>lim),k+(lim-k)*t,sy)
    full=np.zeros((H,W,2),np.float32)
    Y,X=np.mgrid[0:H,0:W].astype(np.float32)
    full[:,X0:X0+CW]=D
    def side(edge,dist,span):
        e=cv2.GaussianBlur(edge.reshape(H,1,2),(1,0),sigmaX=0.1,sigmaY=10).reshape(H,2)
        t=np.clip(dist/span,0,1); w=1-t*t*(3-2*t)
        return e[:,None]*w[None,:,None]
    full[:,:X0]=side(D[:,3],X0-np.arange(X0,dtype=np.float32),X0)
    full[:,X0+CW:]=side(D[:,-4],np.arange(1,W-X0-CW+1,dtype=np.float32),X0)
    sx=np.clip(X+full[...,0],0,W-1);sy=np.maximum(squash(Y+full[...,1]),0)
    E=cv2.remap(B,sx,sy,cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE).astype(np.float32)
    Af=A.astype(np.float32);out=E.copy();out[:,X0:X0+CW]=Af
    def lab(i): return cv2.cvtColor((i/255).astype(np.float32),cv2.COLOR_BGR2LAB)
    for s in 'LR':
        a=Af[:,:BAND] if s=='L' else Af[:,::-1][:,:BAND]
        e=E[:,X0:X0+BAND] if s=='L' else E[:,X0:X0+CW][:,::-1][:,:BAND]
        d=np.linalg.norm(lab(a)-lab(e),axis=2)
        c=cv2.GaussianBlur(d,(0,0),2.0)**1.5+0.15; c[:,:4]=1e4;
        if (n,s) in EDGE: c[EDGE[n,s]:,8:]+=3000
        c[:,-14:]=1e4
        # costura vertical de mínimo coste, con pasos laterales de hasta 6 px
        R=8;M=c.copy();bk=np.zeros(c.shape,int)
        for y in range(1,H):
            pad=np.pad(M[y-1],R,constant_values=1e9)
            st=np.stack([pad[R+k:R+k+BAND]+abs(k)*0.3 for k in range(-R,R+1)])
            j=st.argmin(0);bk[y]=j-R;M[y]+=st[j,np.arange(BAND)]
        p=np.zeros(H,int);p[-1]=M[-1].argmin()
        for y in range(H-1,0,-1):p[y-1]=p[y]+bk[y,p[y]]
        # color: el paisaje adopta el tono del mapa en la costura y lo suelta hacia fuera
        diff=np.stack([cv2.GaussianBlur(a-e,(0,0),6)[y,p[y]] for y in range(H)])
        diff=np.clip(diff,-14,14)
        diff=cv2.GaussianBlur(diff.reshape(H,1,3),(1,0),sigmaX=0.1,sigmaY=12).reshape(H,3)
        xs=np.arange(-X0,BAND,dtype=np.float32)
        w=np.exp(-np.maximum(p[:,None]-xs[None],0)/140)[...,None]
        side_e=E[:,:X0+BAND] if s=='L' else E[:,::-1][:,:X0+BAND]
        side_e=side_e+diff[:,None]*w
        m=(1/(1+np.exp(-(xs[None]-p[:,None])/1.6)))[...,None]
        af=np.zeros_like(side_e);af[:,X0:]=a; 
        res=side_e*(1-m)+af*m; res[:,:X0]=side_e[:,:X0]
        if s=='L': out[:,:X0+BAND]=res
        else: out[:,::-1][:,:X0+BAND]=res
    out=np.clip(out,0,255).astype(np.uint8)

    # primer plano: arbustos y rocas del propio arte tapan las esquinas sin dibujo lateral
    # (origen 'B' paisaje / 'A' mapa, rectángulo x0 y0 x1 y1, voltear, escala, centro x, base y)
    VB=(195,1236,440,1343);OB=(120,1170,408,1322);OC=(1460,1204,1735,1326);SR=(50,1205,190,1290)
    SPR={'valle-aguas':[('B',VB,1,1.2,600,1306),('B',VB,0,1.0,575,1356)],
     'cumbre-piedra':[('B',(375,1216,600,1304),0,1.5,575,1312),('B',(655,1284,772,1342),0,1.0,470,1338),('B',(655,1284,772,1342),1,1.05,608,1336)],
     'oasis-escondido':[('B',OB,1,1.0,590,1335),('B',OB,0,1.0,560,1400),('B',OC,0,1.0,1450,1290),('B',OC,1,1.15,1410,1385)],
     'santuario':[('A',SR,1,1.35,618,1290),('B',(1320,1038,1412,1098),0,1.4,505,1312),('A',SR,0,1.25,570,1358),('A',SR,1,0.8,632,1352)]}
    for src,(x0,y0,x1,y1),flip,sc,cx,base in SPR.get(n,[]):
        I={'A':A,'B':B}[src]; pad=14
        a0,b0,a1,b1=max(x0-pad,0),max(y0-pad,0),min(x1+pad,I.shape[1]),min(y1+pad,H)
        c=I[b0:b1,a0:a1].copy();m=np.zeros(c.shape[:2],np.uint8)
        cv2.grabCut(c,m,(x0-a0,y0-b0,x1-x0,y1-y0),np.zeros((1,65)),np.zeros((1,65)),6,cv2.GC_INIT_WITH_RECT)
        m=((m==1)|(m==3)).astype(np.uint8)
        k,l,st,_=cv2.connectedComponentsWithStats(m);m=(l==1+st[1:,4].argmax()).astype(np.uint8)
        cs,_=cv2.findContours(m,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE);cv2.drawContours(m,cs,-1,1,-1)
        m=cv2.erode(m,np.ones((3,3)));al=cv2.GaussianBlur(m.astype(np.float32),(0,0),1.0)
        if flip:c,al=c[:,::-1],al[:,::-1]
        c=cv2.resize(c,None,fx=sc,fy=sc,interpolation=cv2.INTER_CUBIC);al=cv2.resize(al,(c.shape[1],c.shape[0]))
        px,py=int(cx-c.shape[1]/2),int(base-c.shape[0]);h=min(c.shape[0],H-py)
        al=al[:h,:,None];r=out[py:py+h,px:px+c.shape[1]]
        r[:]=(r*(1-al)+c[:h]*al).round().astype(np.uint8)
    save(ROOT / "panoramas" / f"mapa-{n}.webp", out, quality=90)
    if n in WATER:
        save_water_mask(n, out)
    return n


if __name__ == "__main__":
    chosen = [name.removeprefix("mapa-") for name in sys.argv[1:]] or MAPS
    with ProcessPoolExecutor(max_workers=3) as pool:
        for done in pool.map(bake, chosen):
            print(done, "listo", flush=True)
