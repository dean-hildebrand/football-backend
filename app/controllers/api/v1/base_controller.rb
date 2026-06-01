module Api
  module V1
    class BaseController < ActionController::API
      rescue_from ActiveRecord::RecordNotFound, with: :not_found

      private

      def not_found(error)
        render json: { error: error.message }, status: :not_found
      end

      # Simple offset pagination via ?page= & ?per_page=
      def paginate(scope)
        page     = params.fetch(:page, 1).to_i
        per_page = [params.fetch(:per_page, 25).to_i, 100].min
        scope.limit(per_page).offset((page - 1) * per_page)
      end

      def pagination_meta(scope, base_scope)
        page     = params.fetch(:page, 1).to_i
        per_page = [params.fetch(:per_page, 25).to_i, 100].min
        {
          page:        page,
          per_page:    per_page,
          total_count: base_scope.count,
          total_pages: (base_scope.count.to_f / per_page).ceil
        }
      end
    end
  end
end
