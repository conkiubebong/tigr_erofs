# erofs

Read, extract and build EROFS images, the read-only file system of Android `system`, `vendor`, `product` and `odm`
partitions. Data are `list[int]` byte values; image files are read by ranges, never loaded whole.

## Contents

- [Quick start](quick-start.md)
- [Format and implementation notes](format.md)

## API (`import erofs`)

| Function | What it does |
| --- | --- |
| `erofs_open(data) -> ErofsImage` | open an image held in memory; raises `ValueError` for bad data |
| `erofs_open_reader(reader)` | open an image served by a `Reader` (see `erofs.files.FileReader`) |
| `erofs_inode(img, nid) -> ErofsInode` | load an inode (`mode`, `uid`, `gid`, `size`, `mtime`, `nlink`, `layout`) |
| `erofs_read(img, ino, off, n)` / `erofs_read_all(img, ino)` | file data, whole or a range (LZ4 files decode only the needed extents) |
| `erofs_list_dir(img, nid)` | entries (`name`, `nid`, `ftype`) without `.` and `..` |
| `erofs_lookup(img, "a/b/c")` | node id or -1 |
| `erofs_walk(img) -> list[ErofsNode]` | the whole tree, depth first (`path`, `kind`, `mode`, `uid`, `gid`, `size`, `target`) |
| `erofs_readlink(img, ino)` | symlink target |
| `erofs_xattrs(img, ino)` | extended attributes (`security.selinux`, ...) |
| `erofs_summary(img)` | one line of superblock facts |
| `lz4_block_decompress(src, start, end, size)` | raw LZ4 block decoder |
| `crc32c_raw(seed, data, start, end)` | CRC-32C without the final inversion |

`ErofsImage.checksum_ok` is True when the superblock carries a crc32c and it matches.

## API (`import erofs.mkfs`)

| Function | What it does |
| --- | --- |
| `mk_dir(name, mode, uid, gid)`, `mk_file(name, data, ...)`, `mk_symlink(name, target)`, `mk_special(name, kind, rdev)` | make tree nodes |
| `mk_add(parent, child)` | add a node (same node under two parents = hard link) |
| `mk_xattr(node, name, value)` | add an extended attribute |
| `MkOptions` | `blkbits`, `build_time`, `volume_name`, `uuid`, `checksum`, `compress` ("" or "lz4"), `index` ("full" or "compact") |
| `erofs_build(root, opt) -> list[int]` | the image bytes |

## API (`import erofs.files`, Windows)

| Function | What it does |
| --- | --- |
| `erofs_open_file(path)` | open an image file by ranges |
| `erofs_file_extract(image, dir)` | extract to `dir\rootfs` with an `erofs.txt` manifest (modes, owners, symlinks, devices, xattrs) |
| `erofs_file_pack(dir, image, compress)` | build an image from that folder; new files in `rootfs` are added |
## Files of any size

`erofs.files`: `erofs_file_extract(src, outdir, jobs)`, `erofs_file_pack(srcdir, dst, compress, level, jobs)` (`compress` is empty or `lz4hc`) and `erofs_file_verify(image, srcdir, jobs)`. With `jobs > 1` the work runs in child processes: `main` must call `erofs_worker(args)` first and return if it gives `True`.

LZ4 output now follows the end-of-block rules that real decoders require.
