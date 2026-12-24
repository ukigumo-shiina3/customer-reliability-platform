module Ingest
  module V1
    class DeliveriesController < ApplicationController
      include ActionController::HttpAuthentication::Token::ControllerMethods

      MAX_BYTES = 1.megabyte
      DELIVERIES_PER_MINUTE = 120

      before_action :authenticate
      before_action :limit_rate
      before_action :limit_size

      def events
        receive(Ingestion::EventDelivery)
      end

      def customers
        receive(Ingestion::CustomerDelivery)
      end

      private

      def receive(delivery_class)
        items = read_items(delivery_class::RESOURCE)
        return if performed?

        batch = delivery_class.new(@data_source, items).save!
        render json: {
          received: items.size, accepted: batch.accepted_count, unchanged: batch.unchanged_count,
          rejected: batch.rejections
        }
      end

      # Reads the body itself: Rails' params drop nulls from lists, which would shift the
      # positions reported back to the sender.
      def read_items(name)
        body = JSON.parse(request.raw_post)
        items = body[name] if body.is_a?(Hash)
        return refuse(:bad_request, "invalid_body", "the body must be an object with a list named #{name}") unless items.is_a?(Array)
        return items if items.size <= Ingestion::Delivery::MAX_ITEMS

        refuse(:content_too_large, "too_many_items", "send at most #{Ingestion::Delivery::MAX_ITEMS} items at once")
      rescue JSON::ParserError
        refuse(:bad_request, "invalid_body", "the body is not valid JSON")
      end

      def authenticate
        @data_source = authenticate_with_http_token { |key| DataSource.authenticate(key) }
        refuse(:unauthorized, "unauthorized", "a valid API key is required") unless @data_source
      end

      # For each API key, so that one sender cannot keep the others from being served.
      def limit_rate
        RateCounter.hit!("ingest:#{@data_source.id}", limit: DELIVERIES_PER_MINUTE, period: 1.minute)
      rescue RateCounter::Exceeded => e
        response.headers["Retry-After"] = e.retry_after.to_s
        refuse(:too_many_requests, "too_many_requests", "send at most #{DELIVERIES_PER_MINUTE} deliveries a minute")
      end

      def limit_size
        return if request.raw_post.bytesize <= MAX_BYTES

        refuse(:content_too_large, "too_large", "send at most #{MAX_BYTES} bytes at once")
      end

      def refuse(status, code, message)
        render status:, json: { error: { code:, message: } }
        nil
      end
    end
  end
end
