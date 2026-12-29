require "fileutils"
require "open3"

SOURCE = "../index.c"
LIBS = ["-lm", "-lpthread"]
TOTAL_TESTS = 50
BASELINE = ["gcc", "-O3"]

HAS_GNU_TIME = File.executable?("/usr/bin/time")

def measure
  start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  result = yield
  elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - start
  [elapsed, result]
end

def measure_compile(command)
  if HAS_GNU_TIME
    wrapped = ["/usr/bin/time", "-f", "__MAX_RSS_KB__:%M", *command]
    elapsed, (stdout, stderr, status) = measure { Open3.capture3(*wrapped) }
    mem_mb = nil
    if stderr =~ /__MAX_RSS_KB__:(\d+)/
      mem_mb = ($1.to_f / 1024.0).round(1)
      stderr = stderr.sub(/__MAX_RSS_KB__:\d+\n?/, "")
    end
    [elapsed, mem_mb, stdout, stderr, status]
  else
    elapsed, (stdout, stderr, status) = measure { Open3.capture3(*command) }
    [elapsed, nil, stdout, stderr, status]
  end
end

def parse_summary(output)
  m = output.match(/Summary:\s*([\d.]+)s/)
  m ? m[1].to_f : nil
end

def parse_counts(output)
  if output =~ /\b(\d+),\s*(\d+),\s*(\d+)\b/
    [$1.to_i, $2.to_i, $3.to_i]
  else
    nil
  end
end

def parse_per_test(output)
  tests = {}
  failed = []

  output.each_line do |line|
    clean = line.strip
    next if clean.empty? || clean.start_with?("Summary:")

    if clean =~ /\b(?:FAIL|ERR|ERROR)\b.*?([A-Za-z0-9_:.-]+)/i ||
       clean =~ /^([A-Za-z0-9_:.-]+).*?\b(?:FAIL|ERR|ERROR)\b/i
      name = $1
      failed << name unless %w[FAIL ERR ERROR Summary].include?(name)
    end

    if clean =~ /^\[?(?:OK|PASS|RUN)?\]?\s*([A-Za-z0-9_:.-]+).*?([\d.]+)\s*(ns|us|µs|ms|s)\b/
      name = $1
      val = $2.to_f
      unit = $3
      next if %w[Summary Total Compile Run OK PASS].include?(name)

      sec = case unit
            when "ns" then val * 1e-9
            when "us", "µs" then val * 1e-6
            when "ms" then val * 1e-3
            else val
            end
      tests[name] = sec if sec > 0
    end
  end

  [tests, failed.uniq]
end

def run_and_check(binary)
  return [nil, "ERR", {}, []] unless File.executable?(binary)

  elapsed, result = measure { Open3.capture3(binary) }
  stdout, stderr, status = result
  output = stdout + stderr

  runtime = parse_summary(output) || elapsed
  per_test, failed_tests = parse_per_test(output)
  counts = parse_counts(output)

  status_label =
    if status.success? && output.include?("#{TOTAL_TESTS}, #{TOTAL_TESTS}, 0")
      "OK"
    elsif counts
      total, _passed, failed_cnt = counts
      "ERR[#{failed_cnt}/#{total}]"
    elsif !failed_tests.empty?
      "ERR[#{failed_tests.size}/#{TOTAL_TESTS}]"
    else
      "ERR"
    end

  [runtime, status_label, per_test, failed_tests]
end

def compile_and_run(name, backend, flags, command, binary)
  flag_label = flags.empty? ? "" : flags.join(" ")

  printf "%-10s %-6s %-20s ... ", name, backend, flag_label

  FileUtils.rm_f(binary)

  compile_time, mem_mb, stdout, stderr, status = measure_compile(command)

  unless status.success? && File.executable?(binary)
    puts "COMPILE ERR"
    error = (stderr + stdout).strip
    puts "  #{error.lines.last(5).join}" unless error.empty?

    return {
      name: name, backend: backend, flags: flag_label,
      compile_time: compile_time, mem_mb: mem_mb, runtime: nil,
      status: "COMPILE ERR", per_test: {}, failed_tests: []
    }
  end

  runtime, status_label, per_test, failed_tests = run_and_check(binary)

  mem_str = mem_mb ? " mem=#{mem_mb}MB" : ""
  puts "#{status_label} compile=#{compile_time.round(4)}s#{mem_str} run=#{runtime&.round(4)}s"

  {
    name: name, backend: backend, flags: flag_label,
    compile_time: compile_time, mem_mb: mem_mb, runtime: runtime,
    status: status_label, per_test: per_test, failed_tests: failed_tests
  }
rescue StandardError => e
  puts "ERROR: #{e.message}"
  {
    name: name, backend: backend, flags: flag_label,
    compile_time: nil, mem_mb: nil, runtime: nil,
    status: "ERROR", per_test: {}, failed_tests: []
  }
ensure
  FileUtils.rm_f(binary)
end

MATRIX = [
  { name: "gcc",     command: ["gcc"],       flags: %w[-O0 -O1 -O2 -O3] },
  { name: "clang",   command: ["clang"],     flags: %w[-O0 -O1 -O2 -O3], backend: "LLVM" },
  { name: "zig-cc",  command: ["zig", "cc"], flags: %w[-O3],             backend: "LLVM" },
  { name: "tcc",     command: ["tcc"],       flags: [""] },
  { name: "cproc",   command: ["cproc"],     flags: [""],                backend: "QBE" },
  { name: "antcc",   command: ["antcc"],     flags: %w[-O0 -O3] },
  { name: "madc",    command: ["madc"],      flags: %w[-O0 -O1 -O2],     backend: "MIR" },
  { name: "mucc",    command: ["mucc"],      flags: %w[-O0] },
  { name: "cppgm",   command: ["cppgm"],     flags: %w[-O0 -O1 -O2 -O3], backend: "GM" },
  # { name: "fastcc", command: ["fcc"],      flags: %w[-O0 -O1 -O2 -O3], backend: "Cranelift" },
  { name: "ftlc",    command: ["ftlc"],      flags: %w[-O0 -O3] },
  { name: "badc",    command: ["badc"],      flags: %w[-O0 -O3] },
  { name: "rcc",     command: ["rcc"],       flags: %w[-O0 -O1 -O2 -O3] },

  *%w[LLVM C GM].map do |backend|
    {
      name: "mycc",
      backend: backend,
      flags: [[], ["--final"]],
      build_cmd: ->(flags, binary) { ["mycc", SOURCE, "c", "--backend", backend, *flags, binary] }
    }
  end,
  {
    name: "mycc",
    backend: "QBE",
    flags: [[]],
    build_cmd: ->(flags, binary) { ["mycc", SOURCE, "c", "--backend", "QBE", *flags, binary] }
  }
]

def run_entry(entry, raw_flags)
  name = entry[:name]
  backend = entry[:backend] || "-"
  flags = Array(raw_flags).reject(&:empty?)

  slug = [name, backend, *flags].join("_").gsub(/[^a-zA-Z0-9]/, "_")
  binary = "./bin_index_#{slug}"

  command = if entry[:build_cmd]
              entry[:build_cmd].call(flags, binary)
            else
              entry[:command] + flags + [SOURCE, *LIBS, "-o", binary]
            end

  compile_and_run(name, backend, flags, command, binary)
end

results = MATRIX.flat_map do |entry|
  rows = entry[:flags].map { |flag_set| run_entry(entry, flag_set) }
  puts
  rows
end

base_run = results.find { |r| r[:name] == BASELINE[0] && r[:flags] == BASELINE[1] } ||
           results.find { |r| r[:status] == "OK" && r[:runtime] }

def calc_ratios(row, base_run)
  return ["-", "-"] unless base_run && row[:runtime]

  common_keys = row[:per_test].keys & base_run[:per_test].keys
  if common_keys.size >= 2
    ratios = common_keys.map { |k| row[:per_test][k] / base_run[:per_test][k] }
    geomean = Math.exp(ratios.sum { |x| Math.log(x) } / ratios.size)
    mean = ratios.sum / ratios.size
    return [format("×%.3f", geomean), format("×%.3f", mean)]
  end

  if base_run[:runtime]
    ratio = format("×%.3f", row[:runtime] / base_run[:runtime])
    return [ratio, ratio]
  end

  ["-", "-"]
end

puts "| Compiler | Backend | Flags | Compile (s) | Compile Mem (MB) | Run (s) | Geomean per test | Mean per test | Correctness |"
puts "|----------|---------|-------|-------------|------------------|---------|------------------|---------------|-------------|"

results.each do |r|
  ct = r[:compile_time] ? r[:compile_time].round(1) : ""
  mem = r[:mem_mb] ? r[:mem_mb] : "-"
  rt = r[:runtime] ? r[:runtime].round(1) : ""
  geomean, mean = calc_ratios(r, base_run)

  puts "| #{r[:name]} | #{r[:backend]} | #{r[:flags]} | #{ct} | #{mem} | #{rt} | #{geomean} | #{mean} | #{r[:status]} |"
end

failed_rows = results.reject { |r| r[:failed_tests].empty? }
unless failed_rows.empty?
  puts
  puts "### Failed Tests Breakdown"
  failed_rows.each do |r|
    puts "- **#{r[:name]} #{r[:flags]}** (#{r[:status]}): #{r[:failed_tests].join(', ')}"
  end
end

ok_count = results.count { |r| r[:status] == "OK" }
puts
puts "Total configurations: #{results.size}"
puts "Fully OK: #{ok_count}"
puts "With ERR / Compile Fail: #{results.size - ok_count}"
