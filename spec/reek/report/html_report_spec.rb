# frozen_string_literal: true

require_relative '../../spec_helper'
require_lib 'reek/examiner'
require_lib 'reek/report/html_report'

RSpec.describe Reek::Report::HTMLReport do
  let(:out) { StringIO.new }
  let(:instance) { described_class.new(out_stream: out) }

  context 'with an empty source' do
    let(:examiner) { Reek::Examiner.new('') }

    before do
      instance.add_examiner examiner
    end

    it 'has the text 0 total warnings' do
      instance.show
      out.rewind
      expect(out.string).to include '0 total warnings'
    end
  end
end
