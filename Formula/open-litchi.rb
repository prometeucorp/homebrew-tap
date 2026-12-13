class OpenLitchi < Formula
  desc "Self-hosted autonomous coding agents in isolated Incus KVM VMs"
  homepage "https://github.com/prometeucorp/open-litchi"
  version "0.2.0"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/prometeucorp/open-litchi/releases/download/v0.2.0/litchi-server_0.2.0_darwin_arm64.tar.gz"
      sha256 "c5482a95435e1b74422347b18ca556aa6f1847a376a4eccca4a07e9004273fb3"
    else
      url "https://github.com/prometeucorp/open-litchi/releases/download/v0.2.0/litchi-server_0.2.0_darwin_amd64.tar.gz"
      sha256 "ffe6f173207d299eac9bdb66e8ef0039238e1fecb8d1e9b1a7ce0b9d4cd76952"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/prometeucorp/open-litchi/releases/download/v0.2.0/litchi-server_0.2.0_linux_arm64.tar.gz"
      sha256 "9c795876f44392eb5a82ab258f057a33cd292cc725665d3e8242cc430d10f3ba"
    else
      url "https://github.com/prometeucorp/open-litchi/releases/download/v0.2.0/litchi-server_0.2.0_linux_amd64.tar.gz"
      sha256 "9fbb0627833b35d1648fdbb2fc2a500831d371646e066dd3c440a14d2ed994d8"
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
