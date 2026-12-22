# Quick start

```python
from erofs import erofs_open, erofs_lookup, erofs_inode, erofs_read_all, erofs_list_dir, erofs_walk

img = erofs_open(data)                          # data: the whole image as list[int]
nid = erofs_lookup(img, "etc/hosts")
print(erofs_read_all(img, erofs_inode(img, nid)))
for e in erofs_list_dir(img, img.root_nid):
    print(e.name)
for node in erofs_walk(img):
    print(node.kind, node.path)
```

Big images, straight from the file (Windows; needs `tigr_fs` and `tigr_win32`):

```python
from erofs.files import erofs_open_file, erofs_file_extract, erofs_file_pack

img = erofs_open_file("system.img")             # reads ranges, not the whole file
erofs_file_extract("system.img", "system_dir")  # system_dir\rootfs\... and erofs.txt
erofs_file_pack("system_dir", "system_new.img", "lz4")
```

An Android `system.img` is often a sparse image: unsparse it with `tigr_sparse_img` first. Partitions inside
`super.img` need to be cut out first as well.

Building an image in memory:

```python
from erofs.mkfs import MkOptions, mk_dir, mk_file, mk_add, mk_xattr, erofs_build

root = mk_dir("")
mk_add(root, mk_file("hello", [104, 105]))
opt = MkOptions()
opt.compress = "lz4"
image = erofs_build(root, opt)
```