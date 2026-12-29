#!/usr/bin/env ruby

TOOLS = {
  "clang"  => { command: "clang --version",       url: "https://clang.llvm.org" },
  "gcc"    => { command: "gcc --version",         url: "https://gcc.gnu.org" },
  "tcc"    => { command: "tcc --version", url: "https://bellard.org/tcc/" },
  "cproc"  => { command: "git -C /opt/cproc rev-parse --short HEAD", url: "https://github.com/michaelforney/cproc" },
  "mycc"   => { command: "mycc --version", url: "https://github.com/kostya/myc" },
  "antcc"  => { command: "antcc --version", url: "https://codeberg.org/lsof/antcc" },
  "madc"   => { command: "madc --version", url: "https://github.com/derekbsnider/madc" },
  "zig-cc"   => { command: "zig version", url: "https://ziglang.org" },
  "mucc"   => { command: "mucc --version", url: "https://github.com/Dom-Yan/Mucc" },
  "cppgm"   => { command: "cppgm --version", url: "https://github.com/vishvananda/cppgm" },
  # "fastcc"   => { command: "git -C /opt/fastcc rev-parse --short HEAD", url: "https://github.com/programs2004/fastcc" },
  "ftlc"   => { command: "ftlc --version", url: "https://github.com/rysana-os/ftlc" },
  "badc"   => { command: "badc --version", url: "https://github.com/kromych/badc" },
  "rcc"   => { command: "rcc --version", url: "https://github.com/rurban/rcc" },
}.freeze

def executable?(name)
  ENV.fetch("PATH", "").split(File::PATH_SEPARATOR).any? do |dir|
    File.executable?(File.join(dir, name))
  end
end

TOOLS.each do |name, info|
  command = info[:command].split(" ")
  url     = info[:url]

  unless executable?(command.first)
    puts "* [#{name}](#{url}): `not found`"
    next
  end

  output  = IO.popen(command, err: [:child, :out], &:read)
  version = output.lines.first&.strip
  version = "unknown version" if version.nil? || version.empty?

  puts "* [#{name}](#{url}): `#{version}`"
rescue StandardError => e
  puts "* [#{name}](#{url}): `error: #{e.message}`"
end
