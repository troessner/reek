# frozen_string_literal: true

require_relative '../../spec_helper'
require 'stringio'
require_lib 'reek/source/source_code'

RSpec.describe Reek::Source::SourceCode do
  describe '#syntax_tree' do
    it 'associates comments with the AST' do
      source = "# this is\n# a comment\ndef foo; end"
      source_code = described_class.new(source: source, origin: '(string)')
      result = source_code.syntax_tree
      expect(result.leading_comment).to eq "# this is\n# a comment"
    end

    it 'cleanly processes empty source' do
      source_code = described_class.new(source: '', origin: '(string)')
      result = source_code.syntax_tree
      expect(result.type).to eq :empty
    end

    it 'cleanly processes empty source with comments' do
      source = "# this is\n# a comment\n"
      source_code = described_class.new(source: source, origin: '(string)')
      result = source_code.syntax_tree
      expect(result.type).to eq :empty
    end

    it 'does not crash with sequences incompatible with UTF-8' do
      source = '"\xFF"'
      source_code = described_class.new(source: source, origin: '(string)')
      result = source_code.syntax_tree
      expect(result.children.first).to eq "\xFF"
    end

    context 'when the parser fails' do
      let(:src) { described_class.new(source: code) }
      let(:code) { '== Invalid Syntax ==' }

      it 'raises the error' do
        expect { src.syntax_tree }.to raise_error SyntaxError
      end
    end
  end
end
