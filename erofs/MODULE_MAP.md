# Module map

## Capabilities

| Capability | Public API | Verified target |
| --- | --- | --- |
| Open and inspect an image | `erofs_open`, `erofs_open_reader`, `Reader`, `ErofsImage`, `erofs_summary` | windows-x64 |
| Inodes and data | `erofs_inode`, `erofs_read`, `erofs_read_all`, `erofs_readlink`, `erofs_kind`, `erofs_rdev`, `ErofsInode` | windows-x64 |
| Directories and tree | `erofs_dir_entries`, `erofs_list_dir`, `erofs_lookup`, `erofs_walk`, `ErofsEntry`, `ErofsNode` | windows-x64 |
| Extended attributes | `erofs_xattrs`, `ErofsXattr` | windows-x64 |
| Codecs | `lz4_block_decompress`, `crc32c_raw`, `utf8_decode`, `utf8_encode` | windows-x64 |
| Build an image (mkfs) | `erofs.mkfs`: `MkNode`, `MkOptions`, `mk_dir`, `mk_file`, `mk_symlink`, `mk_special`, `mk_xattr`, `mk_add`, `erofs_build`, `lz4_block_compress` | windows-x64 |
| Files and folders | `erofs.files`: `FileReader`, `erofs_open_file`, `erofs_file_extract`, `erofs_file_pack` | windows-x64 |

Public import: `erofs` (plus `erofs.mkfs` and `erofs.files`); install with `daomai install tigr_erofs`.
Direct dependencies: none for `erofs` and `erofs.mkfs`; `erofs.files` needs `tigr_fs` and `tigr_win32`.

## Scope

Reads: superblock (with crc32c check), compact and extended inodes, flat plain, flat inline, chunk based
(with and without chunk indexes) and LZ4 compressed files (full and compact lcluster indexes, zero padded
pclusters, big pclusters), directories, symlinks, device nodes, shared and inline xattrs.
Writes: uncompressed and LZ4 compressed images (full or compact index), see `docs/format.md`.
Not done: lzma, deflate and zstd compressed data, tail packing and fragments, 48-bit addressing, extra devices,
xattr long prefixes (the name keeps a placeholder prefix), sparse Android images (use `tigr_sparse_img` first),
shared xattrs and chunk files in the writer, hard links on extraction (they become copies).

## Source ownership

Written from the format description. No upstream source is copied.

## Upstream references

- Linux kernel `fs/erofs/erofs_fs.h` and `Documentation/filesystems/erofs.rst`, erofs-utils: the format. See `LICENSE-UPSTREAM`.