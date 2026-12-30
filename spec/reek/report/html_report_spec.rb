# frozen_string_literal: true

require_relative '../../spec_helper'
require_lib 'reek/examiner'
require_lib 'reek/report/html_report'

RSpec.describe Reek::Report::HTMLReport do
  let(:out) { StringIO.new }
  let(:instance) { described_class.new(out_stream: out) }

  before do
    instance.add_examiner examiner
    instance.show
    out.rewind
  end

  context 'with an empty source' do
    let(:examiner) { Reek::Examiner.new('') }

    it 'has the text 0 total warnings' do
      expect(out.string).to include '0 total warnings'
    end
  end

  context 'with a smell whose message contains HTML' do
    let(:examiner) do
      Reek::Examiner.new(<<~RUBY)
        def foo
          bar("<script>alert(1)</script>")
          bar("<script>alert(1)</script>")
        end
      RUBY
    end

    it 'escapes the smell message' do
      report = out.string
      expect(report).not_to include '<script>'
      expect(report).to include '&lt;script&gt;alert(1)&lt;/script&gt;'
    end
  end

  context 'with a smell whose source contains HTML' do
    let(:examiner) do
      source = Reek::Source::SourceCode.from(
        "def foo(a)\n  a\nend\n",
        origin: 'evil<script>alert(2)</script>.rb')
      Reek::Examiner.new(source)
    end

    it 'escapes the smell source' do
      report = out.string
      expect(report).not_to include '<script>'
      expect(report).to include 'evil&lt;script&gt;alert(2)&lt;/script&gt;.rb'
    end
  end
end
