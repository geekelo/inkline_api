class GoogleAuthService
  class Error < StandardError; end

  def self.verify!(credential)
    client_id = ENV.fetch("GOOGLE_CLIENT_ID")
    payload = Google::Auth::IDTokens.verify_oidc(credential, aud: client_id)

    {
      google_uid: payload["sub"],
      email: payload["email"],
      name: payload["name"],
      avatar_url: payload["picture"]
    }
  rescue Google::Auth::IDTokens::VerificationError, KeyError => e
    raise Error, e.message
  end
end
