# frozen_string_literal: true

require_relative '../../spec_helper'
require_lib 'reek/smell_detectors/repeated_conditional'

RSpec.describe Reek::SmellDetectors::RepeatedConditional do
  it 'reports the right values' do
    src = <<-RUBY
      class Alfa
        attr_accessor :bravo

        def charlie
          puts "Repeat 1!" if bravo
        end

        def delta
          puts "Repeat 2!" if bravo
        end

        def echo
          puts "Repeat 3!" if bravo
        end
      end
    RUBY

    expect(src).to reek_of(:RepeatedConditional,
                           lines:   [5, 9, 13],
                           context: 'Alfa',
                           message: "tests 'bravo' at least 3 times",
                           source:  'string',
                           name:    'bravo',
                           count:   3)
  end

  it 'does count all occurrences' do
    src = <<-RUBY
      class Alfa
        attr_accessor :bravo

        def charlie
          puts "Repeat 1!" if bravo
          puts "And again!" if bravo
        end

        def delta
          puts "Repeat 2!" if bravo
        end

        def echo
          puts "Repeat 3!" if bravo
        end
      end
    RUBY

    expect(src).to reek_of(:RepeatedConditional,
                           lines: [5, 6, 10, 14],
                           count: 4)
  end

  it 'does not report two repeated conditionals' do
    src = <<-RUBY
      class Alfa
        attr_accessor :bravo

        def charlie
          puts "Repeat 1!" if bravo
        end

        def delta
          puts "Repeat 2!" if bravo
        end
      end
    RUBY

    expect(src).not_to reek_of(:RepeatedConditional)
  end

  it 'does not combine local variables with the same name in different methods' do
    src = <<-RUBY
      class Alfa
        def bravo
          charlie = 1
          puts :one if charlie
        end

        def delta
          charlie = 2
          puts :two if charlie
        end

        def echo
          charlie = 3
          puts :three if charlie
        end
      end
    RUBY

    expect(src).not_to reek_of(:RepeatedConditional)
  end

  it 'counts checks of a local variable within the same singleton method' do
    src = <<-RUBY
      class Alfa
        def self.bravo(charlie)
          puts :one if charlie
          puts :two if charlie
          case charlie
          when 3 then puts :three
          end
        end

        def self.delta(charlie)
          puts :four if charlie
        end
      end
    RUBY

    expect(src).to reek_of(:RepeatedConditional, lines: [3, 4, 5], name: 'charlie', count: 3)
  end

  it 'reports repeated conditionals regardless of `if` or `case` statements' do
    src = <<-RUBY
      class Alfa
        attr_accessor :bravo

        def charlie
          puts "Repeat 1!" if bravo
        end

        def delta
          case bravo
          when 1 then puts "Repeat 2!"
          else 'nothing'
          end
        end

        def echo
          puts "Repeat 3!" if bravo
        end
      end
    RUBY

    expect(src).to reek_of(:RepeatedConditional)
  end
end
