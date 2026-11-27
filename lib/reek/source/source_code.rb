# frozen_string_literal: true

require_relative '../tree_dresser'
require_relative '../ast/node'

module Reek
  module Source
    #
    # A +SourceCode+ object represents a chunk of Ruby source code.
    #
    class SourceCode
      IO_IDENTIFIER     = 'STDIN'
      STRING_IDENTIFIER = 'string'

      # Initializer.
      #
      # @param source [File|Pathname|IO|String] Ruby source code
      # @param origin [String] Origin of the source code. Will be determined
      #   automatically if left blank.
      def initialize(source:, origin: nil)
        @origin = origin
        @source = source
      end

      # Initializes an instance of SourceCode given a source.
      # This source can come via several different ways:
      # - from Files or Pathnames a la `reek lib/reek/`
      # - from IO (STDIN) a la `echo "class Foo; end" | reek`
      # - from String via our rspec matchers a la `expect("class Foo; end").to reek`
      # - from an existing SourceCode object. This is passed through unchanged
      #
      # @param source [SourceCode|File|Pathname|IO|String] the given source
      # @param origin [String|nil]
      #
      # @return an instance of SourceCode
      def self.from(source, origin: nil)
        case source
        when self then source
        else new(source: source, origin: origin)
        end
      end

      def syntax_tree
        @syntax_tree ||= parse
      end

      def origin
        @origin ||=
          case source
          when File     then source.path
          when IO       then IO_IDENTIFIER
          when Pathname then source.to_s
          when String   then STRING_IDENTIFIER
          end
      end

      private

      def code
        @code ||=
          begin
            str =
              case source
              when File, Pathname then source.read
              when IO             then source.readlines.join
              when String         then source
              end

            str = str.dup if str.frozen?
            str.force_encoding(Encoding::UTF_8)
          end
      end

      attr_reader :parser, :source

      # Parses the given code into an AST and associates the source code comments with it.
      # This AST is then traversed by a TreeDresser which adorns the nodes in the AST
      # with our SexpExtensions.
      # Finally this AST is returned where each node is an anonymous subclass of Reek::AST::Node
      #
      # Given this @code:
      #
      #   # comment about C
      #   class C
      #     def m
      #       puts 'nada'
      #     end
      #   end
      #
      # this method would return something that looks like
      #
      #   (class
      #     (const nil :C) nil
      #     (def :m
      #       (args)
      #       (send nil :puts
      #         (str "nada"))))
      #
      # where each node is possibly adorned with our SexpExtensions (see ast/ast_node_class_map
      # and ast/sexp_extensions for details).
      #
      # @return Reek::AST::Node the AST presentation for the given code
      def parse
        prc = RuboCop::AST::ProcessedSource.new code, RUBY_VERSION.to_f, origin
        process_diagnostics(prc)
        TreeDresser.new.dress(prc.ast, prc.ast_with_comments) || AST::Node.new(:empty)
      end

      def process_diagnostics(processed_source)
        if (err = processed_source.parser_error)
          raise err
        end
        if (err = processed_source.diagnostics.find { _1.level == :error })
          raise SyntaxError, err.render.join("\n")
        end
      end
    end
  end
end
