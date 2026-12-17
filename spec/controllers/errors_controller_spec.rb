require "rails_helper"

RSpec.describe ErrorsController, type: :controller do
  describe "GET #not_found" do
    it "returns not found" do
      get :not_found
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "GET #internal_server_error" do
    it "returns internal_server_error" do
      get :internal_server_error
      expect(response).to have_http_status(:internal_server_error)
    end
  end

  describe "GET #unprocessable_entity" do
    it "returns unprocessable_entity" do
      get :unprocessable_entity
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "GET #service_unavailable" do
    it "returns service_unavailable" do
      get :service_unavailable
      expect(response).to have_http_status(:service_unavailable)
    end
  end

  describe "GET #bad_request" do
    it "returns bad_request" do
      get :bad_request
      expect(response).to have_http_status(:bad_request)
    end
  end
end
