class OpenLitchi < Formula
  desc "Self-hosted autonomous coding agents in isolated Incus KVM VMs"
  homepage "https://github.com/prometeucorp/open-litchi"
  version "0.1.2"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/prometeucorp/open-litchi/releases/download/v0.1.2/litchi-server_0.1.2_darwin_arm64.tar.gz"
      sha256 "bb0023a269282e3d9ef8d9018e9672d4f7d8f1526bb885cc9cfa87572fba8437"
    else
      url "https://github.com/prometeucorp/open-litchi/releases/download/v0.1.2/litchi-server_0.1.2_darwin_amd64.tar.gz"
      sha256 "d99ea698cf170b5d81b900f646f0b97975b9a80d61500b7961e3aa1d469eadb3"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/prometeucorp/open-litchi/releases/download/v0.1.2/litchi-server_0.1.2_linux_arm64.tar.gz"
      sha256 "1cec3f04fd5e7fffcc77dd3c32db27453431af8266f9f676538c7ca34ffcde07"
    else
      url "https://github.com/prometeucorp/open-litchi/releases/download/v0.1.2/litchi-server_0.1.2_linux_amd64.tar.gz"
      sha256 "a20af2577b8b1785a43d013a810b432c3e694b678cea9bfd480e62b45410933d"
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
