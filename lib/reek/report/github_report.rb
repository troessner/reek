# frozen_string_literal: true

require_relative 'base_report'

module Reek
  module Report
    #
    # Displays smells as GitHub Workflow commands.
    #
    # @public
    #
    class GithubReport < BaseReport
      def show
        out_stream.print(workflow_commands.join)
      end

      private

      def workflow_commands
        smells.map do |smell|
          WorkflowCommand.new(smell)
        end
      end

      # Represents a smell as a GitHub Workflow command.
      class WorkflowCommand
        # Characters that must be escaped in GitHub Workflow commands,
        # mapped to their escaped representation.
        # See https://github.com/actions/toolkit/issues/301.
        ESCAPES = {
          '%'  => '%25',
          "\r" => '%0D',
          "\n" => '%0A',
          ':'  => '%3A',
          ','  => '%2C'
        }.freeze

        ESCAPE_PATTERN = /[#{ESCAPES.keys.map { |char| Regexp.escape(char) }.join}]/

        def initialize(smell)
          @smell = smell
        end

        def to_s
          format(
            "::warning file=%<file>s,line=%<line>d::%<message>s\n",
            file: file,
            line: line,
            message: message)
        end

        private

        def file
          @smell.source
        end

        def line
          @smell.lines.first
        end

        def message
          @smell.base_message.gsub(ESCAPE_PATTERN, ESCAPES)
        end
      end
    end
  end
end
