require 'spec_helper'
require 'bugsnag/utility/callback'

RSpec.describe Bugsnag::Utility::Callback do
  subject(:callback_caller) { Bugsnag::Utility::Callback }

  let(:argument) { double('argument') }

  def zero_argument_method
    :no_arguments
  end

  def one_argument_method(argument)
    argument
  end

  def optional_argument_method(argument = nil)
    argument
  end

  describe "callbacks that take no arguments" do
    it "calls a lambda without any arguments" do
      expect(callback_caller.call(-> { :no_arguments }, argument)).to eq(:no_arguments)
    end

    it "calls a lambda with empty parentheses without any arguments" do
      expect(callback_caller.call(->() { :no_arguments }, argument)).to eq(:no_arguments)
    end

    it "calls a proc without any arguments" do
      expect(callback_caller.call(proc { :no_arguments }, argument)).to eq(:no_arguments)
    end

    it "calls a Method without any arguments" do
      expect(callback_caller.call(method(:zero_argument_method), argument)).to eq(:no_arguments)
    end

    it "calls an object that responds to #call without any arguments" do
      callable = Class.new do
        def call
          :no_arguments
        end
      end.new

      expect(callback_caller.call(callable, argument)).to eq(:no_arguments)
    end

    it "calls a class that responds to #call without any arguments" do
      callable = Class.new do
        def self.call
          :no_arguments
        end
      end

      expect(callback_caller.call(callable, argument)).to eq(:no_arguments)
    end
  end

  describe "callbacks that accept an argument" do
    it "calls a lambda with the argument" do
      expect(callback_caller.call(->(argument) { argument }, argument)).to be(argument)
    end

    it "calls a proc with the argument" do
      expect(callback_caller.call(proc { |argument| argument }, argument)).to be(argument)
    end

    it "calls a lambda with an optional argument with the argument" do
      expect(callback_caller.call(->(argument = nil) { argument }, argument)).to be(argument)
    end

    it "calls a proc with an optional argument with the argument" do
      expect(callback_caller.call(proc { |argument = nil| argument }, argument)).to be(argument)
    end

    it "calls a lambda with a splat argument with the argument" do
      expect(callback_caller.call(->(*arguments) { arguments }, argument)).to eq([argument])
    end

    it "calls a Method with the argument" do
      expect(callback_caller.call(method(:one_argument_method), argument)).to be(argument)
    end

    it "calls a Method with an optional argument with the argument" do
      expect(callback_caller.call(method(:optional_argument_method), argument)).to be(argument)
    end

    it "calls an object that responds to #call with the argument" do
      callable = Class.new do
        def call(argument)
          argument
        end
      end.new

      expect(callback_caller.call(callable, argument)).to be(argument)
    end

    it "calls an object that responds to #call through method_missing with the argument" do
      callable = Class.new do
        def method_missing(name, *arguments)
          arguments
        end

        def respond_to_missing?(name, include_private = false)
          name == :call || super
        end
      end.new

      expect(callback_caller.call(callable, argument)).to eq([argument])
    end

    it "calls a double with the argument" do
      callable = spy('callback')

      callback_caller.call(callable, argument)

      expect(callable).to have_received(:call).with(argument)
    end
  end
end
