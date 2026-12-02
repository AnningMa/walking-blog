# 让 _posts 中的普通 Markdown 文件也成为文章，日期取自头部的 date。
Jekyll::Hooks.register :site, :post_read do |site|
  loaded = site.posts.docs.map(&:path)

  Dir.glob(File.join(site.posts.directory, "**", "*.{md,markdown}")).sort.each do |path|
    next if loaded.include?(path)

    post = Jekyll::Document.new(path, :site => site, :collection => site.posts)
    post.read
    unless post.data.key?("date")
      raise Jekyll::Errors::FatalException,
            "#{post.relative_path}: 请在文章头部填写 date: YYYY-MM-DD"
    end

    site.posts.docs << post if site.publisher.publish?(post)
  end

  site.posts.docs.sort!
end

# 保留 Markdown 中可本地预览的图片相对路径，发布时转换为网站路径。
Jekyll::Hooks.register :posts, :post_convert do |post|
  post.content = post.content.gsub(/(<img\b[^>]*\bsrc=)(["'])(.*?)\2/i) do |tag|
    prefix, quote, src = Regexp.last_match.captures
    next tag if src.match?(%r{\A(?:/|#|[a-z][a-z0-9+.-]*:)}i)

    asset = Pathname.new(post.path).dirname.join(src).cleanpath
                    .relative_path_from(Pathname.new(post.site.source)).to_s
    next tag unless asset.start_with?("assets/")

    "#{prefix}#{quote}#{post.site.baseurl}/#{asset}#{quote}"
  end
end
