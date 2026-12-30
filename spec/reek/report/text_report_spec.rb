# frozen_string_literal: true

require_relative '../../spec_helper'
require_lib 'reek/examiner'
require_lib 'reek/report/text_report'
require_lib 'reek/report/heading_formatter'
require_lib 'reek/report/simple_warning_formatter'
require 'rainbow'

RSpec.describe Reek::Report::TextReport do
  let(:output) { StringIO.new }
  let(:instance) { described_class.new(out_stream: output) }

  context 'with a single empty source' do
    before do
      instance.add_examiner Reek::Examiner.new('')
    end

    it 'has an empty quiet_report' do
      instance.show
      output.rewind
      expect(output.string).to be_empty
    end
  end

  context 'with non smelly files' do
    before do
      instance.add_examiner(Reek::Examiner.new('def simple() puts "a" end'))
      instance.add_examiner(Reek::Examiner.new('def simple() puts "a" end'))
    end

    context 'with colors disabled' do
      before do
        Rainbow.enabled = false
      end

      it 'shows total of 0 warnings' do
        instance.show
        output.rewind
        expect(output.string).to end_with "0 total warnings\n"
      end
    end

    context 'with colors enabled' do
      before do
        Rainbow.enabled = true
      end

      it 'has a footer in color' do
        instance.show
        output.rewind
        expect(output.string).to end_with "\e[32m0 total warnings\n\e[0m"
      end
    end
  end

  context 'with a couple of smells' do
    before do
      instance.add_examiner(Reek::Examiner.new('def simple(a) a[3] end'))
      instance.add_examiner(Reek::Examiner.new('def simple(a) a[3] end'))
    end

    context 'with colors disabled' do
      before do
        Rainbow.enabled = false
      end

      it 'has a heading' do
        instance.show
        output.rewind
        expect(output.string).to include 'string -- 2 warnings'
      end

      it 'mentions every smell name' do
        instance.show
        output.rewind
        expect(output.string).
          to include('UncommunicativeParameterName').
          and include('UtilityFunction')
      end

      it 'shows total number of warnings' do
        instance.show
        output.rewind
        expect(output.string).to end_with "4 total warnings\n"
      end
    end

    context 'with colors enabled' do
      before do
        Rainbow.enabled = true
      end

      it 'has a header in color' do
        instance.show
        output.rewind
        expect(output.string).to start_with "\e[36mstring -- \e[0m\e[33m2 warning\e[0m\e[33ms\e[0m"
      end

      it 'shows total number of warnings in color' do
        instance.show
        output.rewind
        expect(output.string).to end_with "\e[31m4 total warnings\n\e[0m"
      end
    end
  end
end
