"""Cloud-patterned white robe, gold lattice, nephrite filigree, layered coiffure."""
from tailor import *

def ornaments():
    ink,leaf,wire,stone='291d30','c39c5f','f3dba2','a52447'
    h='Head'
    # Smooth down the crown and comb the fine hair back to a low clasp.
    for k in [-1,1]:
        for j in range(19):
            v=j/18
            curve([(k*(.007+.072*v),.774-.022*v,-.105+.031*v),
                   (k*(.045+.081*v),.886-.081*v,-.096+.008*v),
                   (k*(.085+.038*v),.862-.11*v,.085),
                   (k*.027,.804,.137)],lambda t:.001+.006*sin(pi*t)**.6,
                  ['160f18','251827','382839','1c1822'][j%4],h,4,6,.65,18)
        # Loose temple hair tapers over the collar.
        for j in range(5):
            curve([(k*(.078+.003*j),.743,-.071),
                   (k*(.106+.005*j),.652,-.096),(k*(.086+.008*j),.526,-.135),
                   (k*(.138+.014*j),.25+.047*j,-.207)],lambda t:.003*(1-.92*t),
                  '241724',lambda p:blend('Chest','Head',(p[1]-.505)*6.),4,5,.52,17)
        for j in range(3):
            curve([(0,.814,.14),(k*.073,.849,.101),(k*(.102+.007*j),.817,.064),
                   (k*(.092+.004*j),.748+.011*j,.011)],.0026,wire if j==1 else leaf,h,2)
        # Ruby drop and gold chain
        for j in range(4):
            oval((k*.107,.663-.009*j,.009),(.0037,.005,.0037),wire,h,2,8,5)
        oval((k*.107,.615,.009),(.0067,.017,.007),stone,h,3)
        # Densely embroidered high collar and crossed brocade binding.
        for j in range(6):
            x=.009+j*.014
            curve([(k*x,.58,-.08+.61*x),(k*(x+.013),.567,-.089+.35*x),
                   (k*(x-.02),.551,-.099+.39*x),(k*x,.521,-.115+.37*x)],.0019,leaf,'Neck',2)
        for j in range(3):
            path=[(k*(.073+.009*j),.563,-.074),(k*(.107+.014*j),.493,-.191),
                  (k*(.063+.008*j),.31,-.185),(-k*(.062-.009*j),.102,-.164)]
            curve(path,.005 if j else .011,('615047',wire,'ede3d6')[j],torso,2 if j==1 else 1,7,1,25)
        # Shoulder mantle with inset fretwork, rounded hanging edges.
        def rim(u,v):
            a=(u-.5)*pi
            return (k*(.073+.225*v**.82+.023*cos(a)),.553-.058*v**2-.055*sin(a)**2+.012*sin(v*pi),(.099+.062*v)*sin(a))
        shoulder=blend('Chest','Collar'+('R' if k>0 else 'L'),.52)
        grid(rim,28,15,'e1ddcf',shoulder,10)
        for v in [.11,.19,.82,.91,.98]:
            sweep([rim(u,v) for u in np.linspace(0,1,36)],.0026 if v<.98 else .005,wire if v>.9 else leaf,shoulder,2)
        for j in range(12):
            sweep([rim((j+t)/12,.5+.268*sin(t*2*pi)) for t in np.linspace(0,1,15)],.0019,leaf,shoulder,2)
        # Interlocking rays from a carved belt ornament, weighted to the waist.
        for j in range(4):
            curve([(k*.02,.054,-.171),(k*.111,.09+.021*j,-.151),(k*.182,.003+j*.011,-.133),(k*.171,.013,-.061)],.004,wire if j%2 else leaf,belt,2)
        for j in range(11):
            a=j*pi/11
            oval((k*.066*sin(a),.048+.061*cos(a),-.185),(.009,.011,.009),leaf,belt,2,9,5)
    oval((0,.048,-.177),(.061,.055,.023),ink,belt,8)
    oval((0,.048,-.198),(.034,.048,.014),wire,belt,2)
    oval((0,.048,-.207),(.023,.035,.016),stone,belt,3)
    # Plum-and-gold comb. No replacement skeleton is needed.
    for j in range(7):
        a=(j-3)/3
        oval((.061*a,.85-.017*a*a,.103),(.013,.027-.012*a*a,.01),leaf,h,2)
    oval((0,.865,.105),(.012,.018,.012),stone,h,3)
