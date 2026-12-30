# frozen_string_literal: true

# On recent macOS releases, Ruby 3.3.0's Socket.tcp with a connect_timeout returns
# a socket even when the connection was refused. vite_ruby relies on it to detect
# the Vite dev server, so it always believed one was running and proxied every
# asset to a closed port instead of using the compiled build (blank page).
#
# Asking for the peer address raises unless the socket is really connected.
module ViteDevServerCheck
  def dev_server_running?
    return false unless super

    # super caches its result for a second, so always confirm it here.
    Socket.tcp(config.host, config.port, connect_timeout: config.dev_server_connect_timeout, &:remote_address)
    true
  rescue SystemCallError, SocketError
    @running = false
  end
end

ViteRuby.prepend(ViteDevServerCheck)
