module Bugsnag
  class Error
    # @return [String] the error's class name
    def error_class
      @exception[:errorClass]
    end

    # @return [String] the error's message
    def error_message
      @exception[:message]
    end

    # @return [Hash] the error's processed stacktrace
    def stacktrace
      @exception[:stacktrace]
    end

    # @return [String] the type of error (always "ruby" unless it has been changed)
    def type
      # the type is only present in the hash once it has been set, so that
      # payloads are unchanged unless the type is changed
      @exception.fetch(:type, TYPE)
    end

    # @api private
    TYPE = "ruby".freeze

    ##
    # @param error_class [String]
    # @param error_message [String]
    # @param stacktrace [Array<Hash>]
    # @param exception [Hash, nil] the exception hash to read from and write to
    #   (see {Report#exceptions}). When omitted, this error owns its own hash
    def initialize(error_class, error_message, stacktrace, exception = nil)
      # All of the error's data lives in a single hash, in the same format as
      # the payload. When an exception hash is given we use it directly, so
      # that changes made through this error are visible in the payload and
      # in the (deprecated) exceptions API, and vice versa
      @exception = exception || {
        errorClass: error_class,
        message: error_message,
        stacktrace: stacktrace
      }
    end

    ##
    # @param error_class [String]
    # @return [void]
    def error_class=(error_class)
      @exception[:errorClass] = error_class
    end

    ##
    # @param error_message [String]
    # @return [void]
    def error_message=(error_message)
      @exception[:message] = error_message
    end

    ##
    # @param type [String]
    # @return [void]
    def type=(type)
      @exception[:type] = type
    end
  end
end
