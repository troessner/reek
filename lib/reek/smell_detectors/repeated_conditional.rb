# frozen_string_literal: true

require_relative '../ast/node'
require_relative 'base_detector'

module Reek
  module SmellDetectors
    #
    # Simulated Polymorphism occurs when
    # * code uses a case statement (especially on a type field);
    # * or code has several if statements in a row
    #   (especially if they're comparing against the same value);
    # * or code uses instance_of?, kind_of?, is_a?, or ===
    #   to decide what type it's working with;
    # * or multiple conditionals in different places test the same value.
    #
    # Conditional code is hard to read and understand, because the reader must
    # hold more state in his head.
    # When the same value is tested in multiple places throughout an application,
    # any change to the set of possible values will require many methods and
    # classes to change. Tests for the type of an object may indicate that the
    # abstraction represented by that type is not completely defined (or understood).
    #
    # +RepeatedConditional+ checks for multiple conditionals
    # testing the same value throughout a single class.
    #
    # See {file:docs/Repeated-Conditional.md} for details.
    class RepeatedConditional < BaseDetector
      # The name of the config field that sets the maximum number of
      # identical conditionals permitted within any single class.
      MAX_IDENTICAL_IFS_KEY = 'max_ifs'
      DEFAULT_MAX_IFS = 2

      BLOCK_GIVEN_CONDITION = ::Parser::AST::Node.new(:send, [nil, :block_given?])

      def self.contexts # :nodoc:
        [:class]
      end

      def self.default_config
        super.merge(MAX_IDENTICAL_IFS_KEY => DEFAULT_MAX_IFS)
      end

      #
      # Checks the given class for multiple identical conditional tests.
      #
      # @return [Array<SmellWarning>]
      def sniff
        repeated_conditions.map do |group|
          lines = group.map(&:line)
          occurs = lines.length
          expression = group.first.format_to_ruby
          smell_warning(
            lines: lines,
            message: "tests '#{expression}' at least #{occurs} times",
            parameters: { name: expression, count: occurs })
        end
      end

      private

      def max_identical_ifs
        @max_identical_ifs ||= value(MAX_IDENTICAL_IFS_KEY, context)
      end

      def repeated_conditions
        conditions.group_by do |condition|
          # Local variable nodes compare equal by name, even in different methods.
          scope = condition.each_ancestor(:def, :defs).first&.source_range if condition.lvar_type?
          [condition, scope]
        end.values.select { |group| group.length > max_identical_ifs }
      end

      def conditions
        [:if, :case].flat_map do |type|
          context.local_nodes(type).filter_map(&:condition)
        end.reject { |condition| condition == BLOCK_GIVEN_CONDITION }
      end
    end
  end
end
