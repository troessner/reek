# frozen_string_literal: true

require_relative '../../spec_helper'
require_lib 'reek/examiner'
require_lib 'reek/smell_warning'
require_lib 'reek/report/json_report'

RSpec.describe Reek::Report::GithubReport do
  let(:out) { StringIO.new }
  let(:instance) { described_class.new(out_stream: out) }

  let(:examiner) do
    Reek::Examiner.new(source)
  end

  context 'with empty source' do
    let(:source) do
      ''
    end

    it 'prints empty string' do
      instance.add_examiner(examiner)
      instance.show
      out.rewind
      expect(out.string).to be_empty
    end
  end

  context 'with smelly source' do
    let(:source) do
      <<~RUBY
        def simple(a)
          a[3]
        end
      RUBY
    end

    it 'prints smells as GitHub Workflow commands' do
      instance.add_examiner(examiner)
      instance.show
      out.rewind
      expect(out.string).to eq <<~TEXT
        ::warning file=string,line=1::UncommunicativeParameterName%3A simple has the parameter name 'a'
        ::warning file=string,line=1::UtilityFunction%3A simple doesn't depend on instance state (maybe move it to another class?)
      TEXT
    end
  end

  context 'with a smell whose message contains escapable characters' do
    let(:smell) do
      Reek::SmellWarning.new(
        'FakeSmell',
        source: 'string',
        lines: [1],
        context: 'simple',
        message: message)
    end

    let(:examiner) do
      instance_double(Reek::Examiner, smells_count: 1, smells: [smell])
    end

    context 'with a colon in the message' do
      let(:message) { 'has a: colon' }

      it 'escapes it as %3A' do
        instance.add_examiner(examiner)
        instance.show
        out.rewind
        expect(out.string).to eq "::warning file=string,line=1::FakeSmell%3A simple has a%3A colon\n"
      end
    end

    context 'with a comma in the message' do
      let(:message) { "takes 'a', 'b'" }

      it 'escapes it as %2C' do
        instance.add_examiner(examiner)
        instance.show
        out.rewind
        expect(out.string).to eq "::warning file=string,line=1::FakeSmell%3A simple takes 'a'%2C 'b'\n"
      end
    end

    context 'with a percent sign, carriage return and line feed in the message' do
      let(:message) { "100%\r\ncoverage" }

      it 'escapes them as %25, %0D and %0A' do
        instance.add_examiner(examiner)
        instance.show
        out.rewind
        expect(out.string).to eq "::warning file=string,line=1::FakeSmell%3A simple 100%25%0D%0Acoverage\n"
      end
    end
  end
end
