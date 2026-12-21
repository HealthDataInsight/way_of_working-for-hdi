# frozen_string_literal: true

require 'test_helper'

module WayOfWorking
  module RakeTasks
    module Generators
      # This class tests the RakeTasks::Init Thor Group (generator)
      class InitTest < Rails::Generators::TestCase
        RAILS_REQUIRE = "require 'way_of_working/tasks' if Rails.env.development? || Rails.env.test?\n"
        BUNDLER_REQUIRE = "require 'way_of_working/tasks'\n"

        tests WayOfWorking::RakeTasks::Generators::Init
        destination WayOfWorking::For::Hdi.root.join('tmp/generators')
        setup :prepare_destination

        test 'generator runs without errors' do
          assert_nothing_raised do
            prepare_rakefile 'vanilla_rails_Rakefile'

            run_generator
          end
        end

        test 'Rails Rakefile is amended and revoked' do
          prepare_rakefile 'vanilla_rails_Rakefile'

          assert_amended_and_revoked RAILS_REQUIRE
        end

        test 'Rubocopped Rails Rakefile is amended' do
          # A rubocopped filename must be (lower) snake case
          prepare_rakefile 'rubocopped_vanilla_rails_Rakefile'

          assert_amended RAILS_REQUIRE
        end

        test 'Bundler Rakefile is amended and revoked' do
          prepare_rakefile 'vanilla_bundler_Rakefile'

          assert_amended_and_revoked BUNDLER_REQUIRE
        end

        test 'Rubocopped Bundler Rakefile is amended' do
          # A rubocopped filename must be (lower) snake case
          prepare_rakefile 'rubocopped_vanilla_bundler_Rakefile'

          assert_amended BUNDLER_REQUIRE
        end

        test 'Empty Rakefile is amended and revoked' do
          prepare_rakefile 'empty_Rakefile'

          assert_amended_and_revoked BUNDLER_REQUIRE
        end

        test 'Missing Rakefile is created' do
          assert_no_file 'Rakefile'

          run_generator
          assert_file('Rakefile') { |content| assert_match(BUNDLER_REQUIRE, content) }

          run_generator [], behavior: :revoke
          assert_file('Rakefile') { |content| refute_match(BUNDLER_REQUIRE, content) }
        end

        private

        # This method will copy a vanilla Rakefile into the destination folder
        def prepare_rakefile(filename)
          FileUtils.copy WayOfWorking::For::Hdi.root.join('test', 'resources', filename),
                         destination_root.join('Rakefile')
        end

        # Checks the generator adds the require line to an existing Rakefile
        def assert_amended(line)
          assert_file('Rakefile') { |content| refute_match(line, content) }

          run_generator
          assert_file('Rakefile') { |content| assert_match(line, content) }
        end

        # Checks the generator adds the require line, and revoking removes it again
        def assert_amended_and_revoked(line)
          assert_amended(line)

          run_generator [], behavior: :revoke
          assert_file('Rakefile') { |content| refute_match(line, content) }
        end
      end
    end
  end
end
