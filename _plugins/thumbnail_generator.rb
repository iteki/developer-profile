require 'fileutils'
Jekyll::Hooks.register :site, :post_write do |site|
  src_dir = File.join(site.source, 'assets/img/photo')
  dst_dir = File.join(site.dest, 'assets/img/photo/thumb')
  next unless Dir.exist?(src_dir)
  FileUtils.mkdir_p(dst_dir)
  script = <<~PY
    import os, sys
    try:
        from PIL import Image, ImageOps
    except ImportError:
        os.system(sys.executable + " -m pip install -q --break-system-packages Pillow")
        from PIL import Image, ImageOps
    src_dir, dst_dir = sys.argv[1], sys.argv[2]
    for name in os.listdir(src_dir):
        if not name.lower().endswith(('.jpg','.jpeg','.png','.webp')):
            continue
        src = os.path.join(src_dir, name)
        dst = os.path.join(dst_dir, name)
        try:
            im = ImageOps.exif_transpose(Image.open(src)).convert('RGB')
            im.thumbnail((600, 600))
            im.save(dst, 'JPEG', quality=80)
        except Exception as e:
            print('thumb fail', name, e)
            import shutil; shutil.copy(src, dst)
  PY
  File.write('/tmp/make_thumbs.py', script)
  system('python3', '/tmp/make_thumbs.py', src_dir, dst_dir)
end
