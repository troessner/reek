# frozen_string_literal: true

require_relative 'module_context'

module Reek
  module Context
    #
    # A context wrapper for any class found in a syntax tree.
    #
    class ClassContext < ModuleContext
      def full_name
        return super unless exp.type == :block

        [parent.full_name, '(anonymous class)'].reject(&:empty?).join('::')
      end
    end
  end
end
