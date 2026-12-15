# -*- ruby -*-

clean_white_space = lambda do |entry|
  entry.gsub(/(\A\n+|\n+\z)/, '') + "\n"
end

require_relative "lib/remote-input/version"

Gem::Specification.new do |spec|
  spec.name = "red-remote-input"
  spec.version = RemoteInput::VERSION
  spec.homepage = "https://github.com/red-data-tools/red-remote-input"
  spec.authors = ["Kouhei Sutou"]
  spec.email = ["kou@clear-code.com"]

  readme = File.read("README.md")
  readme.force_encoding("UTF-8")
  entries = readme.split(/^\#\#\s(.*)$/)
  description = clean_white_space.call(entries[entries.index("Description") + 1])
  spec.summary, spec.description, = description.split(/\n\n+/, 3)
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1"
  spec.files = [
    "README.md",
    "LICENSE.txt",
    "Rakefile",
    "Gemfile",
    "#{spec.name}.gemspec",
  ]
  spec.files += Dir.glob("lib/**/*.rb")
  spec.files += Dir.glob("image/*.*")
  spec.files += Dir.glob("doc/text/*")

  spec.rdoc_options.concat(["--main", "README.md"])
  spec.rdoc_options.concat(["--markup", "markdown"])
  spec.extra_rdoc_files = ["README.md"]

  spec.add_runtime_dependency("rubyzip")

  spec.add_development_dependency("bundler")
  spec.add_development_dependency("rake")
  spec.add_development_dependency("rdoc")
  spec.add_development_dependency("test-unit")
end
