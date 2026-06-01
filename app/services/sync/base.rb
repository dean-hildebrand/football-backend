module Sync
  class Base
    def initialize(client: FootballDataClient.new)
      @client = client
    end

    # def self.call(*args, **kwargs, &block)
    #   new.call(*args, **kwargs, &block)
    # end

    # Shorthand for the above
    def self.call(...) = new.call(...)

      private

      attr_reader :client
  end
end
