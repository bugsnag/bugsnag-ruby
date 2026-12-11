module Bugsnag::Utility
  # @api private
  module Callback
    # the parameter types that a callback can use to accept an argument
    POSITIONAL_PARAMETER_TYPES = [:req, :opt, :rest]

    class << self
      ##
      # Call the given callback with the given argument
      #
      # Callbacks that don't accept an argument are called without one, so that
      # they can be used to ignore a report or breadcrumb by returning 'false'
      #
      # @param callback [Proc, Method, #call]
      # @param argument [Object]
      # @return [Object] the value returned by the callback
      def call(callback, argument)
        if accepts_argument?(callback)
          callback.call(argument)
        else
          callback.call
        end
      end

      private

      ##
      # Does the given callback accept an argument?
      def accepts_argument?(callback)
        parameters = parameters(callback)

        # if we can't tell what parameters the callback has, assume that it
        # accepts the argument
        return true if parameters.nil?

        parameters.any? {|type, _name| POSITIONAL_PARAMETER_TYPES.include?(type) }
      end

      ##
      # Get the parameters of the given callback, or nil if they can't be found
      def parameters(callback)
        # Procs & Methods have to be inspected directly, because their '#call'
        # method accepts any number of arguments
        if callback.is_a?(Proc) || callback.is_a?(Method)
          return callback.parameters
        end

        callback.method(:call).parameters
      rescue NameError
        # the callback responds to '#call' through 'method_missing', so it
        # doesn't have a '#call' method to inspect
        nil
      end
    end
  end
end
