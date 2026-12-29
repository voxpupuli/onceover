require 'spec_helper'
require 'stringio'
require 'rspec/core/sandbox'
require 'onceover/rspec/formatters'

describe OnceoverFormatter do
  # Runs the given example group and returns what the formatter extracts from it
  def failures_of(description, &block)
    failed = RSpec::Core::Sandbox.sandboxed do
      group = RSpec.describe(description, &block)
      group.run
      group.descendants.flat_map(&:examples)
    end

    described_class.new(StringIO.new).extract_failures(double(failed_examples: failed))
  end

  it "groups failures by role and lists the factsets" do
    failures = failures_of('role::web') do
      context('using fact set CentOS-7') { it { raise 'broken' } }
      context('using fact set Debian-12') { it { raise 'broken' } }
    end

    expect(failures).to eq('role::web' => [{ text: 'broken', factsets: %w[CentOS-7 Debian-12] }])
  end

  it "uses the top level description for examples without a parent group" do
    failures = failures_of('hello_world fact') do
      it { raise 'broken' }
    end

    expect(failures).to eq('hello_world fact' => [{ text: 'broken' }])
  end

  it "does not report the context of a custom spec as a factset" do
    failures = failures_of('hello_world fact') do
      context('basic behaviour') { it { raise 'broken' } }
    end

    expect(failures).to eq('hello_world fact' => [{ text: 'broken' }])
  end
end
