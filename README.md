# tigr_erofs

EROFS (Android read-only file system) image reader, extractor and builder in pure Tigr: list, read and extract
`system`/`vendor`/`product` images (also LZ4 compressed ones) without any external tool, and build images again.

See [the documentation](erofs/docs/README.md).

## Install

```sh
daomai install tigr_erofs
daomai install tigr_fs          # only for erofs.files
daomai install tigr_win32       # needed by tigr_fs on Windows
```

DaoMai 0.2.4 does not install dependencies, hence the extra lines. The in-memory API needs none of them.

## Import

```python
import erofs
from erofs.mkfs import erofs_build
from erofs.files import erofs_file_extract, erofs_file_pack
```

## Quick start

```python
from erofs import erofs_open, erofs_lookup, erofs_inode, erofs_read_all

img = erofs_open(data)
print(erofs_read_all(img, erofs_inode(img, erofs_lookup(img, "etc/hosts"))))
```

## Capabilities

- Superblock, compact/extended inodes, flat plain/inline, chunk based and LZ4 compressed data, directories, symlinks, devices, xattrs.
- Images are read by ranges from the file: hundreds of MB need little memory (`erofs.files`).
- `erofs_file_extract` / `erofs_file_pack`: a folder with `rootfs` and an `erofs.txt` manifest (modes, owners, SELinux labels, symlinks, devices).
- `erofs.mkfs`: build uncompressed or LZ4 compressed images from a tree.
- Malformed input raises `ValueError`.

## Origin

Written from the EROFS on-disk format description; see `erofs/LICENSE-UPSTREAM`.