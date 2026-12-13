class OpenLitchi < Formula
  desc "Self-hosted autonomous coding agents in isolated Incus KVM VMs"
  homepage "https://github.com/prometeucorp/open-litchi"
  version "0.1.4"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/prometeucorp/open-litchi/releases/download/v0.1.4/litchi-server_0.1.4_darwin_arm64.tar.gz"
      sha256 "75eee656bceba830a22c0ade23b7c5dcc78ae29e15fdf3fcef0ca2642b4419ea"
    else
      url "https://github.com/prometeucorp/open-litchi/releases/download/v0.1.4/litchi-server_0.1.4_darwin_amd64.tar.gz"
      sha256 "638fa44e2cab57320e9c81de6cd61456789bdc7f3647a4e4f7e229dcd06e45ab"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/prometeucorp/open-litchi/releases/download/v0.1.4/litchi-server_0.1.4_linux_arm64.tar.gz"
      sha256 "f9f634895ba908c76eeb942cecc7706d1dee296c97a95634198127256f78b5fc"
    else
      url "https://github.com/prometeucorp/open-litchi/releases/download/v0.1.4/litchi-server_0.1.4_linux_amd64.tar.gz"
      sha256 "9b508b9fda7d391e47563507ed99206de3e613e9aaa5b3b1469b87864ac8ab81"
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
