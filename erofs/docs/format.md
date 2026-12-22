# Format and implementation notes

All integers are little endian. Block size is `1 << blkszbits` (4096 on Android).

- Superblock at byte 1024: magic `0xE0F5E1E2`, crc32c at +4, `feature_compat` at +8, `blkszbits` at +12, `root_nid` at +14,
  `inos` at +16, `build_time` at +24, `blocks` at +36, `meta_blkaddr` at +40, `xattr_blkaddr` at +44, uuid, volume name,
  `feature_incompat` at +80. The checksum covers the rest of the superblock block from byte 1024 with the checksum field
  zeroed, seed 0xFFFFFFFF, no final inversion.
- An inode with node id `nid` sits at `meta_blkaddr * blocksize + nid * 32`. Compact inodes take 32 bytes, extended 64
  (mtime, 32-bit owners, 32-bit links). Inline xattrs follow the inode: 12 byte header plus `(icount - 1) * 4` bytes.
- Data layouts: 0 flat plain (blocks at `raw_blkaddr`), 2 flat inline (whole blocks at `raw_blkaddr`, the tail after the
  inode and xattrs), 4 chunk based (a table of block addresses, 4 bytes per chunk or 8 with indexes), 1 and 3 compressed.
- Directories: blocks of 12 byte dirents (`nid`, `nameoff`, `file_type`) followed by the names; entries sorted by name.
- Compressed files: an 8 byte map header (algorithm types, cluster bits), then one index per logical cluster
  (4096 bytes of the file). Types: plain, head, non head. A head starts an extent that is stored in one physical cluster
  (`blkaddr`); the following lclusters of the extent are non heads. The full layout (1) has an 8 byte record per
  lcluster, 16 bytes after the inode; the compact layout (3) packs 2 or 16 records into 8 or 32 bytes with a base block
  address. The reader walks the lclusters once and keeps the extents (head start, physical block, block count); only
  the extents a read touches are decoded. LZ4 pclusters may be zero padded in front (`LZ4_0PADDING`).
- The writer packs as much input as fits into one block per extent (greedy LZ4 matches, the last 5 bytes literal), stores
  an extent in a block of zeros followed by the LZ4 data, and keeps files that do not shrink uncompressed.

## What was verified

The reader is checked against a hand-assembled image (byte offsets taken from the format, independent of the writer),
against images built by this module's writer (plain, LZ4 full index, LZ4 compact index, extended inodes, xattrs,
devices, multi-block directories, hard links), and against truncated/corrupt input. The module was written when no real
Android EROFS image was available: images produced by `mkfs.erofs` with compression (compact indexes, big pclusters)
follow the same rules but were checked only against the specification, not against a real image.