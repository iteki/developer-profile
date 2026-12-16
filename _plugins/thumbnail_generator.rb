require 'fileutils'
Jekyll::Hooks.register :site, :post_write do |site|
  src_dir = File.join(site.source, 'assets/img/photo')
  dst_dir = File.join(site.dest, 'assets/img/photo/thumb')
  next unless Dir.exist?(src_dir)
  FileUtils.mkdir_p(dst_dir)
  Dir.glob(File.join(src_dir, '*.{jpg,jpeg,png,webp,JPG,JPEG,PNG}')).each do |src|
    dst = File.join(dst_dir, File.basename(src))
    system('convert', src, '-auto-orient', '-resize', '600x600>', '-quality', '80', dst) ||
      system('magick', src, '-auto-orient', '-resize', '600x600>', '-quality', '80', dst) ||
      FileUtils.cp(src, dst)
  end
end
