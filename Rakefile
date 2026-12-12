# -*- ruby -*-

require "rubygems"
require "bundler/gem_helper"
require "rdoc/task"

base_dir = File.join(File.dirname(__FILE__))

helper = Bundler::GemHelper.new(base_dir)
def helper.version_tag
  version
end

helper.install
spec = helper.gemspec

task default: :test

desc "Run tests"
task :test do
  ruby("test/run.rb")
end

RDoc::Task.new do |rdoc|
  rdoc.options = spec.rdoc_options
  rdoc.rdoc_files.include(*spec.source_paths)
  rdoc.rdoc_files.include(*spec.extra_rdoc_files)
end
