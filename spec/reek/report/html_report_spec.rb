# frozen_string_literal: true

require_relative '../../spec_helper'
require_lib 'reek/examiner'
require_lib 'reek/report/html_report'

RSpec.describe Reek::Report::HTMLReport do
  let(:output) { StringIO.new }
  let(:instance) { described_class.new(out_stream: output) }

  context 'with an empty source' do
    let(:examiner) { Reek::Examiner.new('') }

    before do
      instance.add_examiner examiner
    end

    it 'has the text 0 total warnings' do
      instance.show
      output.rewind
      expect(output.string).to include '0 total warnings'
    end
  end
end
