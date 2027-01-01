{
  # Ajax 9B (fine-tuned Qwen 3.5 9B agent model, https://data.pewdiepie.com/)
  # served raw by llama.cpp, without the Odysseus harness. Off by default:
  #   systemctl --user start ajax
  #   systemctl --user stop ajax
  # OpenAI-compatible API and web UI at http://127.0.0.1:8080/. That is the
  # port omp probes for its built-in `llama.cpp` provider, so the model shows
  # up there as `llama.cpp/ajax` with no omp configuration.
  flake.modules.nixos.ajax =
    { lib, pkgs, ... }:
    let
      # Hashes are upstream's SHA256SUMS at this revision.
      fetch =
        file: sha256:
        pkgs.fetchurl {
          url = "https://huggingface.co/pewdsiepie/Ajax-9B-GGUF/resolve/a6d5f595c758d272b5173f81e6d7f71c9454a8b9/${file}";
          inherit sha256;
        };

      # 4-bit (5.8 GB): the quant upstream benchmarked, and it leaves room on
      # the 16 GB card for the 64k context and the desktop. The 8-bit file is
      # ajax-base-Q8_0.gguf (9.8 GB).
      base = fetch "ajax-base-Q4_K_M.gguf" "0484bdb9ce47c5ffc3f2bdee86c1a7a6a91ae3b31a1563baf73d707160b63723";
      # The fine-tune itself; the base file alone is ablated Qwen.
      adapter = fetch "ajax-adapter-f32.gguf" "9829109f27c7cd01a9ab11e3e9a1a4d8ed1b000d776d373aad05aec43428184f";
      # Vision projector (image input).
      mmproj = fetch "mmproj-ajax-f16.gguf" "c8cdf77cfff9640da21570a7cd9a520eba6385d38f4fd825a3b1a9c6dde16ec9";
    in
    {
      systemd.user.services.ajax = {
        description = "Ajax 9B (llama.cpp server)";
        documentation = [ "https://huggingface.co/pewdsiepie/Ajax-9B-GGUF" ];
        # No wantedBy: started by hand only.
        serviceConfig.ExecStart = toString [
          # Vulkan (RADV) build; flags below are upstream's launch command.
          (lib.getExe' pkgs.llama-cpp-vulkan "llama-server")
          "--model ${base}"
          "--lora ${adapter}"
          "--mmproj ${mmproj}"
          "--alias ajax"
          "--jinja" # chat template from the GGUF; required for tool calls
          "--n-gpu-layers 99"
          "--ctx-size 65536"
          "--temp 1.0"
          # Multi-token-prediction head in the GGUF drafts tokens; no second model.
          "--spec-type draft-mtp"
          "--spec-draft-n-max 3"
          "--host 127.0.0.1"
          "--port 8080"
        ];
      };
    };
}
