require 'fileutils'
Jekyll::Hooks.register :site, :post_write do |site|
  src_dir = File.join(site.source, 'assets/img/photo')
  dst_dir = File.join(site.dest, 'assets/img/photo/thumb')
  next unless Dir.exist?(src_dir)
  FileUtils.mkdir_p(dst_dir)
  Dir.glob(File.join(src_dir, '*.{jpg,jpeg,png,webp,JPG,JPEG,PNG}')).each do |src|
    dst = File.join(dst_dir, File.basename(src))
    ok = system('ffmpeg', '-y', '-loglevel', 'error', '-i', src, '-vf', "scale='min(600,iw)':-2", '-q:v', '5', dst)
    FileUtils.cp(src, dst) unless ok && File.exist?(dst) && File.size(dst) > 0
  end
end
