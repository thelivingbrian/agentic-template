#!/usr/bin/env ruby
# frozen_string_literal: true

require "yaml"

manifest_path = ARGV.fetch(0, "repos.yml")
unless File.file?(manifest_path)
  abort "Repository manifest not found: #{manifest_path}. Copy repos.yml.example to repos.yml first."
end

manifest = YAML.safe_load(File.read(manifest_path), permitted_classes: [], aliases: false)
repositories = manifest.fetch("repositories")
unless repositories.is_a?(Array)
  abort "Expected repositories to be an array in #{manifest_path}."
end

repos_directory = File.expand_path("../repos", __dir__)
repositories.each do |repository|
  name = repository.fetch("name")
  url = repository.fetch("url")

  unless name.is_a?(String) && name.match?(/\A[a-zA-Z0-9._-]+\z/)
    abort "Repository names may contain only letters, digits, dots, underscores, and hyphens."
  end
  unless url.is_a?(String) && !url.empty?
    abort "Repository #{name.inspect} needs a non-empty url."
  end

  destination = File.join(repos_directory, name)
  if File.exist?(destination)
    warn "Skipping #{name}: #{destination} already exists."
    next
  end

  abort "Could not clone #{name}." unless system("git", "clone", url, destination)
end
