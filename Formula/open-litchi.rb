class OpenLitchi < Formula
  desc "Self-hosted autonomous coding agents in isolated Incus KVM VMs"
  homepage "https://github.com/prometeucorp/open-litchi"
  version "0.1.3"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/prometeucorp/open-litchi/releases/download/v0.1.3/litchi-server_0.1.3_darwin_arm64.tar.gz"
      sha256 "c17ead6f25367d5a97c5f77b9efb59a26f56ae41d7764389f4784a5d36674ad6"
    else
      url "https://github.com/prometeucorp/open-litchi/releases/download/v0.1.3/litchi-server_0.1.3_darwin_amd64.tar.gz"
      sha256 "1c245f8a7c7cffb056fa1ce56a0eda803b97dfcbc5e930dbaa19bb0be6d70d5b"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/prometeucorp/open-litchi/releases/download/v0.1.3/litchi-server_0.1.3_linux_arm64.tar.gz"
      sha256 "f61c542a79e47e3c4e73983dcf868126381f45cc5c8da44c41bd39cc214f098c"
    else
      url "https://github.com/prometeucorp/open-litchi/releases/download/v0.1.3/litchi-server_0.1.3_linux_amd64.tar.gz"
      sha256 "3b344c5a50f1731d48b13f80e84ce556116335d6cf33b0d2b672b1e5949f3f27"
    end
  end

  def install
    bin.install "litchi-server"
  end

  def post_install
    (var/"open-litchi").mkpath
  end

  service do
    run [opt_bin/"litchi-server", "--listen", "127.0.0.1:8090", "--data-dir", var/"open-litchi"]
    keep_alive true
    working_dir var/"open-litchi"
    log_path var/"log/open-litchi.log"
    error_log_path var/"log/open-litchi.error.log"
  end

  def caveats
    <<~EOS
      Open Litchi Control Tower (`litchi-server`) has been installed.

      Start in the background with Homebrew services:
        brew services start open-litchi

      Then open the Control Tower UI:
        http://127.0.0.1:8090

      Data directory: #{var}/open-litchi
      Log file:       #{var}/log/open-litchi.log

      Connecting remote Linux KVM homelab / VPS nodes:
        By default the service listens on 127.0.0.1:8090 only. To allow remote
        `litchi-node` daemons to connect, expose it via Tailscale Serve
        (`tailscale serve --bg http://127.0.0.1:8090`) or run manually with
        operator authentication enabled:
          litchi-server --listen 0.0.0.0:8090 --auth-token <random-secret>

        Then open the Control Tower UI -> Frota -> + Adicionar Node to provision
        your Linux KVM homelab via 1-click SSH or a Zero-NAT join command.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/litchi-server --version")
  end
end
