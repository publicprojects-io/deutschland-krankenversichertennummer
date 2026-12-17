# frozen_string_literal: true

require_relative "lib/publicprojects/deutschland_krankenversichertennummer/version"

Gem::Specification.new do |spec|
  spec.name = "publicprojects-deutschland-krankenversichertennummer"
  spec.version = PublicProjects::DeutschlandKrankenversichertennummer::VERSION
  spec.authors = ["Joel Parker Henderson"]
  spec.email = ["joel@joelparkerhenderson.com"]
  spec.summary = "Validate the Health Insurance Number (KVNR) of Germany: format, embedded date and check digit where published."
  spec.description = "The Ruby twin of the Rust crate deutschland-krankenversichertennummer: validate the Health Insurance Number (KVNR) of Germany (Krankenversichertennummer (KVNR)) with the same rules, error kinds and worked examples. No dependencies."
  spec.homepage = "https://github.com/publicprojects-io/deutschland-krankenversichertennummer/tree/main/implementations/ruby"
  spec.licenses = ["MIT", "Apache-2.0", "BSD-3-Clause", "GPL-2.0-only", "GPL-3.0-only", "OGL-UK-3.0", "CC-BY-SA-4.0"]
  spec.required_ruby_version = ">= 3.0"
  spec.metadata = {
    "source_code_uri" => "https://github.com/publicprojects-io/deutschland-krankenversichertennummer/tree/main/implementations/ruby",
    "documentation_uri" => "https://github.com/publicprojects-io/deutschland-krankenversichertennummer/blob/main/implementations/ruby/spec/index.md",
    "rubygems_mfa_required" => "true"
  }
  spec.files = Dir.glob(["lib/**/*.rb", "README.md", "LICENSE.md", "LICENSES/**/*", "spec/index.md"], base: __dir__)
  spec.require_paths = ["lib"]
end
