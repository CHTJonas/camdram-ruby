# Unit test tasks
require 'rake/testtask'
Rake::TestTask.new do |t|
  t.libs << 'test'
  t.test_files = Dir.glob("test/*_tests.rb").sort
  t.verbose = false
  t.warning = false
end

# RubyGems tasks (build, install and release)
require 'bundler/gem_tasks'
