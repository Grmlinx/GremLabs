from pathlib import Path
import tarfile,hashlib,sys,re
from io import BytesIO
folder=Path(sys.argv[1]).resolve()
dest=Path(__file__).parent/'release.tar'
with tarfile.open(dest,'w',format=tarfile.USTAR_FORMAT) as out:
    for p in sorted(folder.iterdir()):
        if p.name in ("saloon.raw","artist.raw","corvid.raw","dog.raw","commuter.raw"):continue
        if p.name not in ('booth.png','world.png','rook.png','actors.png','storm.png','traveller.png') and not re.fullmatch('[a-zA-Z0-9_-]+[.](gd|gdshader|raw)',p.name):continue
        if p.is_symlink():raise ValueError(p)
        t=tarfile.TarInfo(p.name)
        if p.suffix in (".gd", ".gdshader"):
            # Match the original runtime bundle on LF and CRLF checkouts.
            data=p.read_bytes().replace(b"\r\n", b"\n").replace(b"\n", b"\r\n")
            t.size=len(data)
            out.addfile(t, BytesIO(data))
        else:
            t.size=p.stat().st_size
            with p.open('rb') as f:out.addfile(t,f)
print(hashlib.sha256(dest.read_bytes()).hexdigest())
