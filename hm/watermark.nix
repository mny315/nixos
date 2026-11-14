{ pkgs, ... }:

let
  # IOPaint libraries
  libPath = pkgs.lib.makeLibraryPath (
    [
      pkgs.stdenv.cc.cc.lib
      pkgs.zlib
      pkgs.libjpeg
      pkgs.libtiff
      pkgs.freetype
      pkgs.lcms2
      pkgs.libwebp
      pkgs.openjpeg
      pkgs.libglvnd
      pkgs.glib
    ]
    ++ pkgs.lib.optional (pkgs ? libxcrypt-legacy) pkgs.libxcrypt-legacy
  );

  # Wheels are fetched by Nix with fixed hashes, then installed offline.
  sources = [
    {
      name = "accelerate";
      version = "1.15.0";
      filename = "accelerate-1.15.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/8a/4c/34f0450479d01195027260da68d8a3880683f1640c3ca5adf64acb3185f1/accelerate-1.15.0-py3-none-any.whl";
      sha256 = "97eacca0b73e45cb867dbf8c5d5d4dc32219544300e0c8992c7334dc2ef33cec";
    }
    {
      name = "aiofiles";
      version = "23.2.1";
      filename = "aiofiles-23.2.1-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/c5/19/5af6804c4cc0fed83f47bff6e413a98a36618e7d40185cd36e69737f3b0e/aiofiles-23.2.1-py3-none-any.whl";
      sha256 = "19297512c647d4b27a2cf7c34caa7e405c0d60b5560618a29a9fe027b18b0107";
    }
    {
      name = "altair";
      version = "5.5.0";
      filename = "altair-5.5.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/aa/f3/0b6ced594e51cc95d8c1fc1640d3623770d01e4969d29c0bd09945fafefa/altair-5.5.0-py3-none-any.whl";
      sha256 = "91a310b926508d560fe0148d02a194f38b824122641ef528113d029fcd129f8c";
    }
    {
      name = "annotated-doc";
      version = "0.0.5";
      filename = "annotated_doc-0.0.5-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/3e/30/e900b21425a860e195f32e37657aa1f7c7f2b1bfb26f03ca209b90933c06/annotated_doc-0.0.5-py3-none-any.whl";
      sha256 = "117bac03a25ede5df5440e855b32d556049ca169ead221505badf432fed4b101";
    }
    {
      name = "annotated-types";
      version = "0.8.0";
      filename = "annotated_types-0.8.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/99/91/8acff4f5e50511b911bbccb72b8628a49c68ce14148cd9f6431094859a90/annotated_types-0.8.0-py3-none-any.whl";
      sha256 = "f072f4d804ea359e4eaf198b1af7a8b0943881a87f31bb764f8bf219bb9419e0";
    }
    {
      name = "anyio";
      version = "4.15.1";
      filename = "anyio-4.15.1-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/12/b8/4bd346e22b28902df4d651910f5242c28d84e4a5c2435ca5c3f797ed7e2e/anyio-4.15.1-py3-none-any.whl";
      sha256 = "6152fdbbf9a77fdec97731721bebf7c4c44f7c29b424b0065826173efc7ed101";
    }
    {
      name = "attrs";
      version = "26.1.0";
      filename = "attrs-26.1.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/64/b4/17d4b0b2a2dc85a6df63d1157e028ed19f90d4cd97c36717afef2bc2f395/attrs-26.1.0-py3-none-any.whl";
      sha256 = "c647aa4a12dfbad9333ca4e71fe62ddc36f4e63b2d260a37a8b83d2f043ac309";
    }
    {
      name = "bidict";
      version = "0.24.1";
      filename = "bidict-0.24.1-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/97/53/2a3c7d562271ec6b6e38e7216b3104899f8aa4180c0713cb8aaf69e29cd5/bidict-0.24.1-py3-none-any.whl";
      sha256 = "fd3eaa737917d8a14f4baa391670c433c4e3f6f5fd2cd99d4bf436437f432364";
    }
    {
      name = "certifi";
      version = "2026.10.19";
      filename = "certifi-2026.10.19-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/c4/51/29046e48f693c54e5b7412216d447a1d8362c9653148d98c02cdf65fa733/certifi-2026.10.19-py3-none-any.whl";
      sha256 = "42d35340cc5b9ba78e818ddbff0c5b1c2b779de448a340fd1b989f5fa8670e1b";
    }
    {
      name = "charset-normalizer";
      version = "3.5.2";
      filename = "charset_normalizer-3.5.2-cp311-cp311-manylinux2014_x86_64.manylinux_2_17_x86_64.manylinux_2_28_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/e4/ed/cf505d3011ffceb12c2067a7a5d3cfe92b875d4d44bb0ff0d69375e2c184/charset_normalizer-3.5.2-cp311-cp311-manylinux2014_x86_64.manylinux_2_17_x86_64.manylinux_2_28_x86_64.whl";
      sha256 = "211d5a3eb6af8f513b8d4ca19a8c1b7accab1b5f0d3175f9826b03c1a920dc1f";
    }
    {
      name = "click";
      version = "8.5.0";
      filename = "click-8.5.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/58/50/6c0d534c5f134586a8e1ba4e330569e32f057e33372ae556463212fb4cd3/click-8.5.0-py3-none-any.whl";
      sha256 = "255bc9599cf7748b4b1a446ccc735421bd08a2ae529a8b88597d3de5664ee360";
    }
    {
      name = "contourpy";
      version = "1.3.3";
      filename = "contourpy-1.3.3-cp311-cp311-manylinux_2_27_x86_64.manylinux_2_28_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/5f/4b/6157f24ca425b89fe2eb7e7be642375711ab671135be21e6faa100f7448c/contourpy-1.3.3-cp311-cp311-manylinux_2_27_x86_64.manylinux_2_28_x86_64.whl";
      sha256 = "51e79c1f7470158e838808d4a996fa9bac72c498e93d8ebe5119bc1e6becb0db";
    }
    {
      name = "controlnet-aux";
      version = "0.0.3";
      filename = "controlnet_aux-0.0.3-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/d6/e5/0dd94fe4fa6032452c51928bd52e3727197e2a6b334bcce887fa772417b0/controlnet_aux-0.0.3-py3-none-any.whl";
      sha256 = "589d63c1325727f6b35daf4f5ebfb0ebf08252943d05fb262aa3175cbcf53273";
    }
    {
      name = "cuda-bindings";
      version = "12.9.7";
      filename = "cuda_bindings-12.9.7-cp311-cp311-manylinux_2_24_x86_64.manylinux_2_28_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/3a/8a/1251e1794b69865aacd5629936006b18ea0816a495de4ecea9a825556eb3/cuda_bindings-12.9.7-cp311-cp311-manylinux_2_24_x86_64.manylinux_2_28_x86_64.whl";
      sha256 = "c6496a88d84b1209d6651b0370c19c26319e157c22f6d018bf9a358cd8049041";
    }
    {
      name = "cuda-pathfinder";
      version = "1.6.0";
      filename = "cuda_pathfinder-1.6.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/fc/b4/d088047afe39827556df21118cac9ffd20cc3f968c99a7681494d1eb333c/cuda_pathfinder-1.6.0-py3-none-any.whl";
      sha256 = "1503af579d8379c24bdd65528379bc57039b0455be9f5f9686cf8e473a1fce51";
    }
    {
      name = "cuda-toolkit";
      version = "12.8.1";
      filename = "cuda_toolkit-12.8.1-py2.py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/d4/c8/7dce3a0b15b42a3b58e7d96eb22a687d3bf2c44e01d149a6874629cd9938/cuda_toolkit-12.8.1-py2.py3-none-any.whl";
      sha256 = "adc7906af4ecbf9a352f9dca5734eceb21daec281ccfcf5675e1d2f724fc2cba";
    }
    {
      name = "cycler";
      version = "0.12.1";
      filename = "cycler-0.12.1-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/e7/05/c19819d5e3d95294a6f5947fb9b9629efb316b96de511b418c53d245aae6/cycler-0.12.1-py3-none-any.whl";
      sha256 = "85cef7cff222d8644161529808465972e51340599459b8ac3ccbac5a854e0d30";
    }
    {
      name = "diffusers";
      version = "0.27.2";
      filename = "diffusers-0.27.2-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/75/c5/3b84fd731dd93c549a0c25657e4ce5a957aeccd32d60dba2958cd3cdac23/diffusers-0.27.2-py3-none-any.whl";
      sha256 = "85da5cd1098ab428535d592136973ec0c3f12f78148c94b379cb9f02d2414e75";
    }
    {
      name = "easydict";
      version = "1.13";
      filename = "easydict-1.13-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/05/ec/fa6963f1198172c2b75c9ab6ecefb3045991f92f75f5eb41b6621b198123/easydict-1.13-py3-none-any.whl";
      sha256 = "6b787daf4dcaf6377b4ad9403a5cee5a86adbc0ca9a5bcf5410e9902002aeac2";
    }
    {
      name = "einops";
      version = "0.8.2";
      filename = "einops-0.8.2-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/2a/09/f8d8f8f31e4483c10a906437b4ce31bdf3d6d417b73fe33f1a8b59e34228/einops-0.8.2-py3-none-any.whl";
      sha256 = "54058201ac7087911181bfec4af6091bb59380360f069276601256a76af08193";
    }
    {
      name = "fastapi";
      version = "0.108.0";
      filename = "fastapi-0.108.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/d4/e0/d5d6482e992a1892f3a9a62f6a9154944ae5b276e7da1cf92faa02e3a107/fastapi-0.108.0-py3-none-any.whl";
      sha256 = "8c7bc6d315da963ee4cdb605557827071a9a7f95aeb8fcdd3bde48cdc8764dd7";
    }
    {
      name = "ffmpy";
      version = "1.0.0";
      filename = "ffmpy-1.0.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/55/56/dd3669eccebb6d8ac81e624542ebd53fe6f08e1b8f2f8d50aeb7e3b83f99/ffmpy-1.0.0-py3-none-any.whl";
      sha256 = "5640e5f0fd03fb6236d0e119b16ccf6522db1c826fdf35dcb87087b60fd7504f";
    }
    {
      name = "filelock";
      version = "3.32.3";
      filename = "filelock-3.32.3-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/a7/8e/50f46a9c0ce8d2861a394c1347caae037ea0431d2f67d7feb151cbc4649a/filelock-3.32.3-py3-none-any.whl";
      sha256 = "7f0ca4bcc0e181c60dbbd8aa9ab5b120ebb99e4e064e83636340056f833a1f09";
    }
    {
      name = "fonttools";
      version = "4.67.0";
      filename = "fonttools-4.67.0-cp311-cp311-manylinux2014_x86_64.manylinux_2_17_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/b3/74/6117d6bec5736133fffd5cc4500426ddd43c761df9b380c796cd2268c069/fonttools-4.67.0-cp311-cp311-manylinux2014_x86_64.manylinux_2_17_x86_64.whl";
      sha256 = "59f44309ce78851c9621ee88e3f667ca3fbcc89dc0e8641336be3f12ba06bfd4";
    }
    {
      name = "fsspec";
      version = "2026.7.0";
      filename = "fsspec-2026.7.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/fd/3c/6a2bf344106328fd04963664a60b9bb6496fc25df8e962fcdc1367285fb9/fsspec-2026.7.0-py3-none-any.whl";
      sha256 = "b57ddbafedfaef7018c1ecab32aa200a9d7ca26b77965f64e48b70061249d279";
    }
    {
      name = "gradio";
      version = "4.21.0";
      filename = "gradio-4.21.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/68/6c/28d4a841651b32b2e8b4bdc55cfe96785e5cce63ce2c07d039df2c0abfd3/gradio-4.21.0-py3-none-any.whl";
      sha256 = "521376440e4d5347f48798a15439497910041db4a522187fd8e3807a909c4a8e";
    }
    {
      name = "gradio_client";
      version = "0.12.0";
      filename = "gradio_client-0.12.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/cd/4d/5b430cc0fbb19b20368e9cd791700270c9551dab7234e6501b1587c414de/gradio_client-0.12.0-py3-none-any.whl";
      sha256 = "ead1d3016cd42e9275cf62dd3227ab4472d4093da1a1c6c3c0fe6ca516e9d31f";
    }
    {
      name = "h11";
      version = "0.16.0";
      filename = "h11-0.16.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/04/4b/29cac41a4d98d144bf5f6d33995617b185d14b22401f75ca86f384e87ff1/h11-0.16.0-py3-none-any.whl";
      sha256 = "63cf8bbe7522de3bf65932fda1d9c2772064ffb3dae62d55932da54b31cb6c86";
    }
    {
      name = "httpcore";
      version = "1.0.9";
      filename = "httpcore-1.0.9-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/7e/f5/f66802a942d491edb555dd61e3a9961140fd64c90bce1eafd741609d334d/httpcore-1.0.9-py3-none-any.whl";
      sha256 = "2d400746a40668fc9dec9810239072b40b4484b640a8c38fd654a024c7a1bf55";
    }
    {
      name = "httpx";
      version = "0.28.1";
      filename = "httpx-0.28.1-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/2a/39/e50c7c3a983047577ee07d2a9e53faf5a69493943ec3f6a384bdc792deb2/httpx-0.28.1-py3-none-any.whl";
      sha256 = "d909fcccc110f8c7faf814ca82a9a4d816bc5a6dbfea25d6591d6985b8ba59ad";
    }
    {
      name = "huggingface-hub";
      version = "0.25.2";
      filename = "huggingface_hub-0.25.2-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/64/09/a535946bf2dc88e61341f39dc507530411bb3ea4eac493e5ec833e8f35bd/huggingface_hub-0.25.2-py3-none-any.whl";
      sha256 = "1897caf88ce7f97fe0110603d8f66ac264e3ba6accdf30cd66cc0fed5282ad25";
    }
    {
      name = "idna";
      version = "3.20";
      filename = "idna-3.20-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/58/a2/bb081bab032533a855d44de1d56f8e8426114ff1ba5d1f07a438a0a654f8/idna-3.20-py3-none-any.whl";
      sha256 = "ab7ae7122974553370f0bdb919e1a960b2cd1bc1ef0276416d896db81c14582c";
    }
    {
      name = "ImageIO";
      version = "2.38.1";
      filename = "imageio-2.38.1-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/7d/8a/3b7f62b9df56460959f1b9bef094248d2a4d7f393c5b0d2da8efcdf0e40e/imageio-2.38.1-py3-none-any.whl";
      sha256 = "36d23eb7423d2fb63f637098758edb3d2df3687f7125e0a5ce8596572022dcf9";
    }
    {
      name = "importlib_metadata";
      version = "9.0.1";
      filename = "importlib_metadata-9.0.1-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/b3/55/ecca97ae19075f1fac62def77731e7f535e6c1fb8f92ff08160c5e6dade8/importlib_metadata-9.0.1-py3-none-any.whl";
      sha256 = "bba5600596a7e21f3eef53281cf28d6a5195634d2f2b78ff9501a3272c6eaab0";
    }
    {
      name = "importlib_resources";
      version = "6.5.2";
      filename = "importlib_resources-6.5.2-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/a4/ed/1f1afb2e9e7f38a545d628f864d562a5ae64fe6f7a10e28ffb9b185b4e89/importlib_resources-6.5.2-py3-none-any.whl";
      sha256 = "789cfdc3ed28c78b67a06acb8126751ced69a3d5f79c095a98298cd8a760ccec";
    }
    {
      name = "IOPaint";
      version = "1.6.0";
      filename = "IOPaint-1.6.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/9d/c2/9ba1370a36daa5f4828bffc9e04c89210d6ce82792b00a3f296fd1fac43f/IOPaint-1.6.0-py3-none-any.whl";
      sha256 = "b38c6987a27ddd995da60ea7e24e033ff3326b6d3082ed11966b009faf89a878";
    }
    {
      name = "Jinja2";
      version = "3.1.6";
      filename = "jinja2-3.1.6-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/62/a1/3d680cbfd5f4b8f15abc1d571870c5fc3e594bb582bc3b64ea099db13e56/jinja2-3.1.6-py3-none-any.whl";
      sha256 = "85ece4451f492d0c13c5dd7c13a64681a86afae63a5f347908daf103ce6d2f67";
    }
    {
      name = "jsonschema";
      version = "4.26.0";
      filename = "jsonschema-4.26.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/69/90/f63fb5873511e014207a475e2bb4e8b2e570d655b00ac19a9a0ca0a385ee/jsonschema-4.26.0-py3-none-any.whl";
      sha256 = "d489f15263b8d200f8387e64b4c3a75f06629559fb73deb8fdfb525f2dab50ce";
    }
    {
      name = "jsonschema-specifications";
      version = "2025.9.1";
      filename = "jsonschema_specifications-2025.9.1-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/41/45/1a4ed80516f02155c51f51e8cedb3c1902296743db0bbc66608a0db2814f/jsonschema_specifications-2025.9.1-py3-none-any.whl";
      sha256 = "98802fee3a11ee76ecaca44429fda8a41bff98b00a0f2838151b113f210cc6fe";
    }
    {
      name = "kiwisolver";
      version = "1.5.1";
      filename = "kiwisolver-1.5.1-cp311-cp311-manylinux2014_x86_64.manylinux_2_17_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/89/00/05c2d0369ac322d22d5c05f84b5c4a6856fa6207fbae42869108a28f0383/kiwisolver-1.5.1-cp311-cp311-manylinux2014_x86_64.manylinux_2_17_x86_64.whl";
      sha256 = "95a02752aa032eef4aed01cda6d9b687c669bd0396bf4519eef8bba22a286720";
    }
    {
      name = "lazy-loader";
      version = "0.6";
      filename = "lazy_loader-0.6-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/23/93/4e45e37f26c820216704b36b8e67cc55c490a7abd287a78a26a2c0e21386/lazy_loader-0.6-py3-none-any.whl";
      sha256 = "77253be3391b06124a0e16105bd663b6c54470af1a9ca8e1cf026f38d58ed056";
    }
    {
      name = "loguru";
      version = "0.7.3";
      filename = "loguru-0.7.3-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/0c/29/0348de65b8cc732daa3e33e67806420b2ae89bdce2b04af740289c5c6c8c/loguru-0.7.3-py3-none-any.whl";
      sha256 = "31a33c10c8e1e10422bfd431aeb5d351c7cf7fa671e3c4df004162264b28220c";
    }
    {
      name = "markdown-it-py";
      version = "4.2.0";
      filename = "markdown_it_py-4.2.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/b3/81/4da04ced5a082363ecfa159c010d200ecbd959ae410c10c0264a38cac0f5/markdown_it_py-4.2.0-py3-none-any.whl";
      sha256 = "9f7ebbcd14fe59494226453aed97c1070d83f8d24b6fc3a3bcf9a38092641c4a";
    }
    {
      name = "MarkupSafe";
      version = "2.1.5";
      filename = "MarkupSafe-2.1.5-cp311-cp311-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/97/18/c30da5e7a0e7f4603abfc6780574131221d9148f323752c2755d48abad30/MarkupSafe-2.1.5-cp311-cp311-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      sha256 = "b91c037585eba9095565a3556f611e3cbfaa42ca1e865f7b8015fe5c7336d5a5";
    }
    {
      name = "matplotlib";
      version = "3.11.2";
      filename = "matplotlib-3.11.2-cp311-cp311-manylinux2014_x86_64.manylinux_2_17_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/2e/a4/1ca765c63a60e3096ae2ad132eb25f6f7eab0377418cd0472808befd9665/matplotlib-3.11.2-cp311-cp311-manylinux2014_x86_64.manylinux_2_17_x86_64.whl";
      sha256 = "07d9b9fa60cd4c393692f50d0bb03123242ddf61c99bb0e95e75feb354e7c1a8";
    }
    {
      name = "mdurl";
      version = "0.1.2";
      filename = "mdurl-0.1.2-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/b3/38/89ba8ad64ae25be8de66a6d463314cf1eb366222074cfda9ee839c56a4b4/mdurl-0.1.2-py3-none-any.whl";
      sha256 = "84008a41e51615a49fc9966191ff91509e3c40b939176e643fd50a5c2196b8f8";
    }
    {
      name = "mpmath";
      version = "1.3.0";
      filename = "mpmath-1.3.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/43/e3/7d92a15f894aa0c9c4b49b8ee9ac9850d6e63b03c9c32c0367a13ae62209/mpmath-1.3.0-py3-none-any.whl";
      sha256 = "a0b2b9fe80bbcd81a6647ff13108738cfb482d481d826cc0e02f5b35e5c88d2c";
    }
    {
      name = "narwhals";
      version = "2.27.1";
      filename = "narwhals-2.27.1-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/d1/89/5d4c86da1130d9059681e5b6cd7645df5c10279a6a079c5c37dcb2cc6f3f/narwhals-2.27.1-py3-none-any.whl";
      sha256 = "d057df13f5852b8e157596e82eb5e955fad267425df5e420e0ee9863da483b31";
    }
    {
      name = "networkx";
      version = "3.6.1";
      filename = "networkx-3.6.1-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/9e/c9/b2622292ea83fbb4ec318f5b9ab867d0a28ab43c5717bb85b0a5f6b3b0a4/networkx-3.6.1-py3-none-any.whl";
      sha256 = "d47fbf302e7d9cbbb9e2555a0d267983d2aa476bac30e90dfbe5669bd57f3762";
    }
    {
      name = "numpy";
      version = "1.26.4";
      filename = "numpy-1.26.4-cp311-cp311-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/3a/d0/edc009c27b406c4f9cbc79274d6e46d634d139075492ad055e3d68445925/numpy-1.26.4-cp311-cp311-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      sha256 = "666dbfb6ec68962c033a450943ded891bed2d54e6755e35e5835d63f4f6931d5";
    }
    {
      name = "nvidia-cublas-cu12";
      version = "12.8.4.1";
      filename = "nvidia_cublas_cu12-12.8.4.1-py3-none-manylinux_2_27_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/dc/61/e24b560ab2e2eaeb3c839129175fb330dfcfc29e5203196e5541a4c44682/nvidia_cublas_cu12-12.8.4.1-py3-none-manylinux_2_27_x86_64.whl";
      sha256 = "8ac4e771d5a348c551b2a426eda6193c19aa630236b418086020df5ba9667142";
    }
    {
      name = "nvidia-cuda-cupti-cu12";
      version = "12.8.90";
      filename = "nvidia_cuda_cupti_cu12-12.8.90-py3-none-manylinux2014_x86_64.manylinux_2_17_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/f8/02/2adcaa145158bf1a8295d83591d22e4103dbfd821bcaf6f3f53151ca4ffa/nvidia_cuda_cupti_cu12-12.8.90-py3-none-manylinux2014_x86_64.manylinux_2_17_x86_64.whl";
      sha256 = "ea0cb07ebda26bb9b29ba82cda34849e73c166c18162d3913575b0c9db9a6182";
    }
    {
      name = "nvidia-cuda-nvrtc-cu12";
      version = "12.8.93";
      filename = "nvidia_cuda_nvrtc_cu12-12.8.93-py3-none-manylinux2010_x86_64.manylinux_2_12_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/05/6b/32f747947df2da6994e999492ab306a903659555dddc0fbdeb9d71f75e52/nvidia_cuda_nvrtc_cu12-12.8.93-py3-none-manylinux2010_x86_64.manylinux_2_12_x86_64.whl";
      sha256 = "a7756528852ef889772a84c6cd89d41dfa74667e24cca16bb31f8f061e3e9994";
    }
    {
      name = "nvidia-cuda-runtime-cu12";
      version = "12.8.90";
      filename = "nvidia_cuda_runtime_cu12-12.8.90-py3-none-manylinux2014_x86_64.manylinux_2_17_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/0d/9b/a997b638fcd068ad6e4d53b8551a7d30fe8b404d6f1804abf1df69838932/nvidia_cuda_runtime_cu12-12.8.90-py3-none-manylinux2014_x86_64.manylinux_2_17_x86_64.whl";
      sha256 = "adade8dcbd0edf427b7204d480d6066d33902cab2a4707dcfc48a2d0fd44ab90";
    }
    {
      name = "nvidia-cudnn-cu12";
      version = "9.19.0.56";
      filename = "nvidia_cudnn_cu12-9.19.0.56-py3-none-manylinux_2_27_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/c5/41/65225d42fba06fb3dd3972485ea258e7dd07a40d6e01c95da6766ad87354/nvidia_cudnn_cu12-9.19.0.56-py3-none-manylinux_2_27_x86_64.whl";
      sha256 = "ac6ad90a075bb33a94f2b4cf4622eac13dd4dc65cf6dd9c7572a318516a36625";
    }
    {
      name = "nvidia-cufft-cu12";
      version = "11.3.3.83";
      filename = "nvidia_cufft_cu12-11.3.3.83-py3-none-manylinux2014_x86_64.manylinux_2_17_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/1f/13/ee4e00f30e676b66ae65b4f08cb5bcbb8392c03f54f2d5413ea99a5d1c80/nvidia_cufft_cu12-11.3.3.83-py3-none-manylinux2014_x86_64.manylinux_2_17_x86_64.whl";
      sha256 = "4d2dd21ec0b88cf61b62e6b43564355e5222e4a3fb394cac0db101f2dd0d4f74";
    }
    {
      name = "nvidia-cufile-cu12";
      version = "1.13.1.3";
      filename = "nvidia_cufile_cu12-1.13.1.3-py3-none-manylinux2014_x86_64.manylinux_2_17_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/bb/fe/1bcba1dfbfb8d01be8d93f07bfc502c93fa23afa6fd5ab3fc7c1df71038a/nvidia_cufile_cu12-1.13.1.3-py3-none-manylinux2014_x86_64.manylinux_2_17_x86_64.whl";
      sha256 = "1d069003be650e131b21c932ec3d8969c1715379251f8d23a1860554b1cb24fc";
    }
    {
      name = "nvidia-curand-cu12";
      version = "10.3.9.90";
      filename = "nvidia_curand_cu12-10.3.9.90-py3-none-manylinux_2_27_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/fb/aa/6584b56dc84ebe9cf93226a5cde4d99080c8e90ab40f0c27bda7a0f29aa1/nvidia_curand_cu12-10.3.9.90-py3-none-manylinux_2_27_x86_64.whl";
      sha256 = "b32331d4f4df5d6eefa0554c565b626c7216f87a06a4f56fab27c3b68a830ec9";
    }
    {
      name = "nvidia-cusolver-cu12";
      version = "11.7.3.90";
      filename = "nvidia_cusolver_cu12-11.7.3.90-py3-none-manylinux_2_27_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/85/48/9a13d2975803e8cf2777d5ed57b87a0b6ca2cc795f9a4f59796a910bfb80/nvidia_cusolver_cu12-11.7.3.90-py3-none-manylinux_2_27_x86_64.whl";
      sha256 = "4376c11ad263152bd50ea295c05370360776f8c3427b30991df774f9fb26c450";
    }
    {
      name = "nvidia-cusparse-cu12";
      version = "12.5.8.93";
      filename = "nvidia_cusparse_cu12-12.5.8.93-py3-none-manylinux2014_x86_64.manylinux_2_17_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/c2/f5/e1854cb2f2bcd4280c44736c93550cc300ff4b8c95ebe370d0aa7d2b473d/nvidia_cusparse_cu12-12.5.8.93-py3-none-manylinux2014_x86_64.manylinux_2_17_x86_64.whl";
      sha256 = "1ec05d76bbbd8b61b06a80e1eaf8cf4959c3d4ce8e711b65ebd0443bb0ebb13b";
    }
    {
      name = "nvidia-cusparselt-cu12";
      version = "0.7.1";
      filename = "nvidia_cusparselt_cu12-0.7.1-py3-none-manylinux2014_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/56/79/12978b96bd44274fe38b5dde5cfb660b1d114f70a65ef962bcbbed99b549/nvidia_cusparselt_cu12-0.7.1-py3-none-manylinux2014_x86_64.whl";
      sha256 = "f1bb701d6b930d5a7cea44c19ceb973311500847f81b634d802b7b539dc55623";
    }
    {
      name = "nvidia-nccl-cu12";
      version = "2.28.9";
      filename = "nvidia_nccl_cu12-2.28.9-py3-none-manylinux_2_18_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/4a/4e/44dbb46b3d1b0ec61afda8e84837870f2f9ace33c564317d59b70bc19d3e/nvidia_nccl_cu12-2.28.9-py3-none-manylinux_2_18_x86_64.whl";
      sha256 = "485776daa8447da5da39681af455aa3b2c2586ddcf4af8772495e7c532c7e5ab";
    }
    {
      name = "nvidia-nvjitlink-cu12";
      version = "12.8.93";
      filename = "nvidia_nvjitlink_cu12-12.8.93-py3-none-manylinux2010_x86_64.manylinux_2_12_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/f6/74/86a07f1d0f42998ca31312f998bd3b9a7eff7f52378f4f270c8679c77fb9/nvidia_nvjitlink_cu12-12.8.93-py3-none-manylinux2010_x86_64.manylinux_2_12_x86_64.whl";
      sha256 = "81ff63371a7ebd6e6451970684f916be2eab07321b73c9d244dc2b4da7f73b88";
    }
    {
      name = "nvidia-nvshmem-cu12";
      version = "3.4.5";
      filename = "nvidia_nvshmem_cu12-3.4.5-py3-none-manylinux2014_x86_64.manylinux_2_17_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/b5/09/6ea3ea725f82e1e76684f0708bbedd871fc96da89945adeba65c3835a64c/nvidia_nvshmem_cu12-3.4.5-py3-none-manylinux2014_x86_64.manylinux_2_17_x86_64.whl";
      sha256 = "042f2500f24c021db8a06c5eec2539027d57460e1c1a762055a6554f72c369bd";
    }
    {
      name = "nvidia-nvtx-cu12";
      version = "12.8.90";
      filename = "nvidia_nvtx_cu12-12.8.90-py3-none-manylinux2014_x86_64.manylinux_2_17_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/a2/eb/86626c1bbc2edb86323022371c39aa48df6fd8b0a1647bc274577f72e90b/nvidia_nvtx_cu12-12.8.90-py3-none-manylinux2014_x86_64.manylinux_2_17_x86_64.whl";
      sha256 = "5b17e2001cc0d751a5bc2c6ec6d26ad95913324a4adb86788c944f8ce9ba441f";
    }
    {
      name = "omegaconf";
      version = "2.4.0";
      filename = "omegaconf-2.4.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/4f/bd/0d9f8247b0819385213d09564eda5c52d3673313c2414d51f72883ec24cd/omegaconf-2.4.0-py3-none-any.whl";
      sha256 = "f141a664c777582405e3cc6e0545ecc79429e79f844995b1a6e71c35946a025c";
    }
    {
      name = "opencv-python";
      version = "4.11.0.86";
      filename = "opencv_python-4.11.0.86-cp37-abi3-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/2c/8b/90eb44a40476fa0e71e05a0283947cfd74a5d36121a11d926ad6f3193cc4/opencv_python-4.11.0.86-cp37-abi3-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      sha256 = "6b02611523803495003bd87362db3e1d2a0454a6a63025dc6658a9830570aa0d";
    }
    {
      name = "orjson";
      version = "3.13.0";
      filename = "orjson-3.13.0-cp311-cp311-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/cd/cc/c0874f13819ae346d69ca00d074d464710b494abd4442bdebf75ac404a98/orjson-3.13.0-cp311-cp311-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      sha256 = "89bcf2d4bc6c9a7e1763c8cf534f38712e66b76a0fefda7fb7785462f0d635e4";
    }
    {
      name = "packaging";
      version = "26.3";
      filename = "packaging-26.3-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/63/34/ba1c580383c9eada3711951fef0795c80b829a078d72188184bcab9dd527/packaging-26.3-py3-none-any.whl";
      sha256 = "d7193f7c8e4e93f444fde0262bf90af30e16fa0ad0ad44cb553c87339b23cd1c";
    }
    {
      name = "pandas";
      version = "2.3.3";
      filename = "pandas-2.3.3-cp311-cp311-manylinux_2_24_x86_64.manylinux_2_28_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/bf/c9/63f8d545568d9ab91476b1818b4741f521646cbdd151c6efebf40d6de6f7/pandas-2.3.3-cp311-cp311-manylinux_2_24_x86_64.manylinux_2_28_x86_64.whl";
      sha256 = "b98560e98cb334799c0b07ca7967ac361a47326e9b4e5a7dfb5ab2b1c9d35a1b";
    }
    {
      name = "peft";
      version = "0.7.1";
      filename = "peft-0.7.1-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/8b/1b/aee2a330d050c493642d59ba6af51f3910cb138ea48ede228c84c204a5af/peft-0.7.1-py3-none-any.whl";
      sha256 = "a1b7dc222254ce2161b32b88cc6f2bd7387712d20c478c98c586c59112112e46";
    }
    {
      name = "piexif";
      version = "1.1.3";
      filename = "piexif-1.1.3-py2.py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/2c/d8/6f63147dd73373d051c5eb049ecd841207f898f50a5a1d4378594178f6cf/piexif-1.1.3-py2.py3-none-any.whl";
      sha256 = "3bc435d171720150b81b15d27e05e54b8abbde7b4242cddd81ef160d283108b6";
    }
    {
      name = "Pillow";
      version = "9.5.0";
      filename = "Pillow-9.5.0-cp311-cp311-manylinux_2_28_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/3d/59/e6bd2c3715ace343d9739276ceed79657fe116923238d102cf731ab463dd/Pillow-9.5.0-cp311-cp311-manylinux_2_28_x86_64.whl";
      sha256 = "8d935f924bbab8f0a9a28404422da8af4904e36d5c33fc6f677e4c4485515625";
    }
    {
      name = "pillow-avif-plugin";
      version = "1.6.0";
      filename = "pillow_avif_plugin-1.6.0-cp311-cp311-manylinux_2_28_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/49/12/058670ac803ccccd1f43dd03d05cbcaddf1dcae482daa3e04ad5ca8a229d/pillow_avif_plugin-1.6.0-cp311-cp311-manylinux_2_28_x86_64.whl";
      sha256 = "4c28e352036891d10eb1b04df1c04a605dfe62b0bc7f1a00493e018639229886";
    }
    {
      name = "pip";
      version = "26.2.2";
      filename = "pip-26.2.2-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/3f/06/3e4420302363fbb71be3c7f35ce042f54bfca330e3e66b3a2e3c4cca579f/pip-26.2.2-py3-none-any.whl";
      sha256 = "fd7f4dfa8190e014013b9f08f3e973f4e4c26ffd179a204895533a7254813a70";
    }
    {
      name = "psutil";
      version = "7.2.2";
      filename = "psutil-7.2.2-cp36-abi3-manylinux2010_x86_64.manylinux_2_12_x86_64.manylinux_2_28_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/b5/70/5d8df3b09e25bce090399cf48e452d25c935ab72dad19406c77f4e828045/psutil-7.2.2-cp36-abi3-manylinux2010_x86_64.manylinux_2_12_x86_64.manylinux_2_28_x86_64.whl";
      sha256 = "076a2d2f923fd4821644f5ba89f059523da90dc9014e85f8e45a5774ca5bc6f9";
    }
    {
      name = "pydantic";
      version = "2.14.1";
      filename = "pydantic-2.14.1-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/35/ea/a56b9fe5066f3537b7882f77e9c5dfb26d8c2eefdaed9b5fc73d57b4dc22/pydantic-2.14.1-py3-none-any.whl";
      sha256 = "9195d967ec791692a04438115466764fb8b9a27b31f14a760437694f40d6b454";
    }
    {
      name = "pydantic_core";
      version = "2.50.1";
      filename = "pydantic_core-2.50.1-cp311-cp311-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/ed/60/7f2ae89c37e69a3dc0da9ff57b0388c285542c688d05f36767770429de85/pydantic_core-2.50.1-cp311-cp311-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      sha256 = "8812592c85d0edf423f10eadcef42716d71e8219085ad9e85b775057b7306133";
    }
    {
      name = "pydub";
      version = "0.25.1";
      filename = "pydub-0.25.1-py2.py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/a6/53/d78dc063216e62fc55f6b2eebb447f6a4b0a59f55c8406376f76bf959b08/pydub-0.25.1-py2.py3-none-any.whl";
      sha256 = "65617e33033874b59d87db603aa1ed450633288aefead953b30bded59cb599a6";
    }
    {
      name = "Pygments";
      version = "2.21.0";
      filename = "pygments-2.21.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/71/46/17f022dd3e953bf20a04a028a21ec746d942f8d2af30fa0f124fa0e6a684/pygments-2.21.0-py3-none-any.whl";
      sha256 = "2363c69b61c4a97c838da3b130dcd6468f4848992b21a82f2a63ec34377137d9";
    }
    {
      name = "pyparsing";
      version = "3.3.3";
      filename = "pyparsing-3.3.3-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/38/bb/d215ee7c73b61497b28a5503f9f53523f294fcc936762b7caf90e0c1c2b5/pyparsing-3.3.3-py3-none-any.whl";
      sha256 = "ece8c00a69cf01b45d0b1dedabb469c90d8caf996d4fda40f147627a122849a4";
    }
    {
      name = "python-dateutil";
      version = "2.9.0.post0";
      filename = "python_dateutil-2.9.0.post0-py2.py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/ec/57/56b9bcc3c9c6a792fcbaf139543cee77261f3651ca9da0c93f5c1221264b/python_dateutil-2.9.0.post0-py2.py3-none-any.whl";
      sha256 = "a8b2bc7bffae282281c8140a97d3aa9c14da0b136dfe83f850eea9a5f7470427";
    }
    {
      name = "python-engineio";
      version = "4.14.0";
      filename = "python_engineio-4.14.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/e5/de/07cfd386974c2a26a7bde41f2111be29bbfc92b9ea0bb76694415a4a1a78/python_engineio-4.14.0-py3-none-any.whl";
      sha256 = "9f0fe275fb7d67bfc1a632421adf22949fd4843bd9c458c004b0a89cede302a2";
    }
    {
      name = "python-multipart";
      version = "0.0.32";
      filename = "python_multipart-0.0.32-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/e1/04/e8135ebd1ad02c56ec633277529b2602ff99ff634be76cdba5744cf554fd/python_multipart-0.0.32-py3-none-any.whl";
      sha256 = "ff6d3f776f16878c894e52e107296ffc890e913c611b1a4ec6c44e2821fe2e23";
    }
    {
      name = "python-socketio";
      version = "5.7.2";
      filename = "python_socketio-5.7.2-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/5c/27/3a215e5fc16e371fa8e9bca75d37e120d05c8dd5030905b6657ae8c96d13/python_socketio-5.7.2-py3-none-any.whl";
      sha256 = "d9a9f047e6fdd306c852fbac36516f4b495c2096f8ad9ceb8803b8e5ff5622e3";
    }
    {
      name = "pytz";
      version = "2026.5";
      filename = "pytz-2026.5-py2.py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/4f/ef/c66110d46fb800dda0bf33164182dfadabe26a90e4476844d502a23dca8e/pytz-2026.5-py2.py3-none-any.whl";
      sha256 = "e658af3757f9e26a9d25dd2aff38335acd92bc9104f890a894b2c1ba28311b03";
    }
    {
      name = "PyYAML";
      version = "6.0.3";
      filename = "pyyaml-6.0.3-cp311-cp311-manylinux2014_x86_64.manylinux_2_17_x86_64.manylinux_2_28_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/71/60/917329f640924b18ff085ab889a11c763e0b573da888e8404ff486657602/pyyaml-6.0.3-cp311-cp311-manylinux2014_x86_64.manylinux_2_17_x86_64.manylinux_2_28_x86_64.whl";
      sha256 = "b8bb0864c5a28024fac8a632c443c87c5aa6f215c0b126c449ae1a150412f31d";
    }
    {
      name = "referencing";
      version = "0.37.0";
      filename = "referencing-0.37.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/2c/58/ca301544e1fa93ed4f80d724bf5b194f6e4b945841c5bfd555878eea9fcb/referencing-0.37.0-py3-none-any.whl";
      sha256 = "381329a9f99628c9069361716891d34ad94af76e461dcb0335825aecc7692231";
    }
    {
      name = "regex";
      version = "2026.9.29";
      filename = "regex-2026.9.29-cp311-cp311-manylinux2014_x86_64.manylinux_2_17_x86_64.manylinux_2_28_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/8a/70/aa08d1d2b294894b365e5f8ba5380fe3f8546acdb81f10639dfd74209c37/regex-2026.9.29-cp311-cp311-manylinux2014_x86_64.manylinux_2_17_x86_64.manylinux_2_28_x86_64.whl";
      sha256 = "612b709381c0355b70d89cdb51b7f670591ed5cbbc0e3b5337488019dc667b65";
    }
    {
      name = "requests";
      version = "2.34.2";
      filename = "requests-2.34.2-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/a0/f4/c67b0b3f1b9245e8d266f0f112c500d50e5b4e83cb6f3b71b6528104182a/requests-2.34.2-py3-none-any.whl";
      sha256 = "2a0d60c172f83ac6ab31e4554906c0f3b3588d37b5cb939b1c061f4907e278e0";
    }
    {
      name = "rich";
      version = "15.0.0";
      filename = "rich-15.0.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/82/3b/64d4899d73f91ba49a8c18a8ff3f0ea8f1c1d75481760df8c68ef5235bf5/rich-15.0.0-py3-none-any.whl";
      sha256 = "33bd4ef74232fb73fe9279a257718407f169c09b78a87ad3d296f548e27de0bb";
    }
    {
      name = "rpds-py";
      version = "2026.9.1";
      filename = "rpds_py-2026.9.1-cp311-cp311-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/2d/5c/aac3b960fd55d37b49f77c0eebbe043eaf36762ebd48e7b46951e59c1c05/rpds_py-2026.9.1-cp311-cp311-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      sha256 = "136a1c3fe4402b7008bc81cb62ee538481795b61a7e83df88dff3b3f02b726ff";
    }
    {
      name = "ruff";
      version = "0.17.1";
      filename = "ruff-0.17.1-py3-none-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/62/86/5566290219708ce2928f3a29c4f843a1185b341ec6111c4631a33c5ceced/ruff-0.17.1-py3-none-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      sha256 = "a6ef98e51de8ef38082f90653ceeb84944bd7673783eea13e1647c5b9b064189";
    }
    {
      name = "safetensors";
      version = "0.8.0";
      filename = "safetensors-0.8.0-cp310-abi3-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/28/50/f203ff3a3ddfe19308efc83c5a3a29ed02bf786732ec35e68bf9162f3365/safetensors-0.8.0-cp310-abi3-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      sha256 = "fd6f3f93c9a0a7cc2788ee63fb763353d4bd2e89b0751bc78fcf7dda00bea774";
    }
    {
      name = "scikit-image";
      version = "0.24.0";
      filename = "scikit_image-0.24.0-cp311-cp311-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/ad/96/138484302b8ec9a69cdf65e8d4ab47a640a3b1a8ea3c437e1da3e1a5a6b8/scikit_image-0.24.0-cp311-cp311-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      sha256 = "fa27b3a0dbad807b966b8db2d78da734cb812ca4787f7fbb143764800ce2fa9c";
    }
    {
      name = "scipy";
      version = "1.17.1";
      filename = "scipy-1.17.1-cp311-cp311-manylinux_2_27_x86_64.manylinux_2_28_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/09/7d/af933f0f6e0767995b4e2d705a0665e454d1c19402aa7e895de3951ebb04/scipy-1.17.1-cp311-cp311-manylinux_2_27_x86_64.manylinux_2_28_x86_64.whl";
      sha256 = "43af8d1f3bea642559019edfe64e9b11192a8978efbd1539d7bc2aaa23d92de4";
    }
    {
      name = "semantic-version";
      version = "2.10.0";
      filename = "semantic_version-2.10.0-py2.py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/6a/23/8146aad7d88f4fcb3a6218f41a60f6c2d4e3a72de72da1825dc7c8f7877c/semantic_version-2.10.0-py2.py3-none-any.whl";
      sha256 = "de78a3b8e0feda74cabc54aab2da702113e33ac9d9eb9d2389bcf1f58b7d9177";
    }
    {
      name = "setuptools";
      version = "78.1.0";
      filename = "setuptools-78.1.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/54/21/f43f0a1fa8b06b32812e0975981f4677d28e0f3271601dc88ac5a5b83220/setuptools-78.1.0-py3-none-any.whl";
      sha256 = "3e386e96793c8702ae83d17b853fb93d3e09ef82ec62722e61da5cd22376dcd8";
    }
    {
      name = "shellingham";
      version = "1.5.4";
      filename = "shellingham-1.5.4-py2.py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/e0/f9/0595336914c5619e5f28a1fb793285925a8cd4b432c9da0a987836c7f822/shellingham-1.5.4-py2.py3-none-any.whl";
      sha256 = "7ecfff8f2fd72616f7481040475a65b2bf8af90a56c89140852d1120324e8686";
    }
    {
      name = "simple-websocket";
      version = "1.1.0";
      filename = "simple_websocket-1.1.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/52/59/0782e51887ac6b07ffd1570e0364cf901ebc36345fea669969d2084baebb/simple_websocket-1.1.0-py3-none-any.whl";
      sha256 = "4af6069630a38ed6c561010f0e11a5bc0d4ca569b36306eb257cd9a192497c8c";
    }
    {
      name = "six";
      version = "1.17.0";
      filename = "six-1.17.0-py2.py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/b7/ce/149a00dd41f10bc29e5921b496af8b574d8413afcd5e30dfa0ed46c2cc5e/six-1.17.0-py2.py3-none-any.whl";
      sha256 = "4721f391ed90541fddacab5acf947aa0d3dc7d27b2e1e8eda2be8970586c3274";
    }
    {
      name = "starlette";
      version = "0.32.0.post1";
      filename = "starlette-0.32.0.post1-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/40/9e/6bfa6be40034fa04cc50e2a81d24a4e5b89279c688b51380d70ac31c0556/starlette-0.32.0.post1-py3-none-any.whl";
      sha256 = "cd0cb10ddb49313f609cedfac62c8c12e56c7314b66d89bb077ba228bada1b09";
    }
    {
      name = "sympy";
      version = "1.14.0";
      filename = "sympy-1.14.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/a2/09/77d55d46fd61b4a135c444fc97158ef34a095e5681d0a6c10b75bf356191/sympy-1.14.0-py3-none-any.whl";
      sha256 = "e091cc3e99d2141a0ba2847328f5479b05d94a6635cb96148ccb3f34671bd8f5";
    }
    {
      name = "tifffile";
      version = "2026.3.3";
      filename = "tifffile-2026.3.3-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/1a/e4/e804505f87627cd8cdae9c010c47c4485fd8c1ce31a7dd0ab7fcc4707377/tifffile-2026.3.3-py3-none-any.whl";
      sha256 = "e8be15c94273113d31ecb7aa3a39822189dd11c4967e3cc88c178f1ad2fd1170";
    }
    {
      name = "timm";
      version = "1.0.30";
      filename = "timm-1.0.30-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/f5/85/b897716d0fa016af23b11e6526f5ef76d2013e8bc36b9c7ce15d9200e456/timm-1.0.30-py3-none-any.whl";
      sha256 = "c8e27adf6801a2fdfb570dbbdd171f2f084756eefc673df8cfaab06bd14864f3";
    }
    {
      name = "tokenizers";
      version = "0.21.4";
      filename = "tokenizers-0.21.4-cp39-abi3-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/f2/90/273b6c7ec78af547694eddeea9e05de771278bd20476525ab930cecaf7d8/tokenizers-0.21.4-cp39-abi3-manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      sha256 = "51b7eabb104f46c1c50b486520555715457ae833d5aee9ff6ae853d1130506ff";
    }
    {
      name = "tomlkit";
      version = "0.12.0";
      filename = "tomlkit-0.12.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/68/4f/12207897848a653d03ebbf6775a29d949408ded5f99b2d87198bc5c93508/tomlkit-0.12.0-py3-none-any.whl";
      sha256 = "926f1f37a1587c7a4f6c7484dae538f1345d96d793d9adab5d3675957b1d0766";
    }
    {
      name = "torch";
      version = "2.11.0+cu128";
      filename = "torch-2.11.0+cu128-cp311-cp311-manylinux_2_28_x86_64.whl";
      url = "https://download-r2.pytorch.org/whl/cu128/torch-2.11.0%2Bcu128-cp311-cp311-manylinux_2_28_x86_64.whl";
      sha256 = "c9a7ca4c74fae10a58e6175b4b2cea953f9322bb6562bbf339ad6a05f52190ad";
    }
    {
      name = "torchvision";
      version = "0.26.0+cu128";
      filename = "torchvision-0.26.0+cu128-cp311-cp311-manylinux_2_28_x86_64.whl";
      url = "https://download-r2.pytorch.org/whl/cu128/torchvision-0.26.0%2Bcu128-cp311-cp311-manylinux_2_28_x86_64.whl";
      sha256 = "8f2629d056570c929b0a1d5473d9cb0320b90bda1764bda353553a72cc6b2069";
    }
    {
      name = "tqdm";
      version = "4.70.1";
      filename = "tqdm-4.70.1-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/a7/03/921a3d3c75785aca9ebfbfcabfbc3a1be12e2ab5265deb026d55a5a3f83e/tqdm-4.70.1-py3-none-any.whl";
      sha256 = "c293e525e6fef9c20e8728fd4612df02a0aa31bb5fe91ecd93e123b1b7bffa73";
    }
    {
      name = "transformers";
      version = "4.48.3";
      filename = "transformers-4.48.3-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/b6/1a/efeecb8d83705f2f4beac98d46f2148c95ecd7babfb31b5c0f1e7017e83d/transformers-4.48.3-py3-none-any.whl";
      sha256 = "78697f990f5ef350c23b46bf86d5081ce96b49479ab180b2de7687267de8fd36";
    }
    {
      name = "triton";
      version = "3.6.0";
      filename = "triton-3.6.0-cp311-cp311-manylinux_2_27_x86_64.manylinux_2_28_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/e0/12/b05ba554d2c623bffa59922b94b0775673de251f468a9609bc9e45de95e9/triton-3.6.0-cp311-cp311-manylinux_2_27_x86_64.manylinux_2_28_x86_64.whl";
      sha256 = "e8e323d608e3a9bfcc2d9efcc90ceefb764a82b99dea12a86d643c72539ad5d3";
    }
    {
      name = "typer";
      version = "0.27.3";
      filename = "typer-0.27.3-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/07/ea/2e31b67051e91a133189e9c000c222502ddc6969856416de0d095de4c0b0/typer-0.27.3-py3-none-any.whl";
      sha256 = "e50022f28b82a86313e54501317a1db64bf8f8d036ff8cfe5ca7e47675454aff";
    }
    {
      name = "typer-config";
      version = "1.4.0";
      filename = "typer_config-1.4.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/31/43/540f046ad3e5d805a94454178ccaa8aa4d5179cfa33a802a84ae4af69faa/typer_config-1.4.0-py3-none-any.whl";
      sha256 = "e1f0287006810e08e9a063e40941f08531482810f74ffc2a25f6a8c22127fadf";
    }
    {
      name = "typing-inspection";
      version = "0.4.4";
      filename = "typing_inspection-0.4.4-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/67/81/4add07e5172b7ac40d8ed5ff580409a7801a4fe26d529bdd915401dabfbe/typing_inspection-0.4.4-py3-none-any.whl";
      sha256 = "65b8397ba37ccbce054456aaccddfc91e6e3083c92824df348d96ca832f3f147";
    }
    {
      name = "typing_extensions";
      version = "4.16.0";
      filename = "typing_extensions-4.16.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/49/d3/b8441a820a491ddfc024b0b0cf0393375b75ea13866d9c66727e54c2fc80/typing_extensions-4.16.0-py3-none-any.whl";
      sha256 = "481caa481374e813c1b176ada14e97f1f67a4539ce9cfeb3f350d78d6370c2e8";
    }
    {
      name = "tzdata";
      version = "2026.5";
      filename = "tzdata-2026.5-py2.py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/94/21/1e5995a1c920cce14e4bffae20c665ec10e7ed03ab25e006cd741092b718/tzdata-2026.5-py2.py3-none-any.whl";
      sha256 = "b683bd1b6659ddcd810ff02ad09ba821d4bf1065072805063eb35c49617905ac";
    }
    {
      name = "urllib3";
      version = "2.8.0";
      filename = "urllib3-2.8.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/92/9d/c4e665119135114480843e7ab388fa94d8480650450e6f8e26b70d323a4c/urllib3-2.8.0-py3-none-any.whl";
      sha256 = "0cf3cae568d36aa9576b28dfb35f11328f1cb974ca7647d9475ebb86c75ac6e3";
    }
    {
      name = "uvicorn";
      version = "0.54.0";
      filename = "uvicorn-0.54.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/38/0c/b54a4fdd7f90a3af8b02ebc9ce6712c2c208b7926a2f7bad95c33ebbe943/uvicorn-0.54.0-py3-none-any.whl";
      sha256 = "505bdb0f318731d45f1f712071fc781a8981f6847a31c902c9f5e652d4f67faf";
    }
    {
      name = "websockets";
      version = "11.0.3";
      filename = "websockets-11.0.3-cp311-cp311-manylinux_2_5_x86_64.manylinux1_x86_64.manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      url = "https://files.pythonhosted.org/packages/a9/5e/b25c60067d700e811dccb4e3c318eeadd3a19d8b3620de9f97434af777a7/websockets-11.0.3-cp311-cp311-manylinux_2_5_x86_64.manylinux1_x86_64.manylinux_2_17_x86_64.manylinux2014_x86_64.whl";
      sha256 = "def07915168ac8f7853812cc593c71185a16216e9e4fa886358a17ed0fd9fcf6";
    }
    {
      name = "wheel";
      version = "0.48.0";
      filename = "wheel-0.48.0-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/2e/29/69cfbb602cd91690c55d38ba9fe53e6a7e76a6fa647bf38f19c138d25449/wheel-0.48.0-py3-none-any.whl";
      sha256 = "3217dcc807155e45db462d7ef2431f5ddda0d7273b700d05a67b271ceb1287ab";
    }
    {
      name = "wsproto";
      version = "1.3.2";
      filename = "wsproto-1.3.2-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/a4/f5/10b68b7b1544245097b2a1b8238f66f2fc6dcaeb24ba5d917f52bd2eed4f/wsproto-1.3.2-py3-none-any.whl";
      sha256 = "61eea322cdf56e8cc904bd3ad7573359a242ba65688716b0710a5eb12beab584";
    }
    {
      name = "yacs";
      version = "0.1.8";
      filename = "yacs-0.1.8-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/38/4f/fe9a4d472aa867878ce3bb7efb16654c5d63672b86dc0e6e953a67018433/yacs-0.1.8-py3-none-any.whl";
      sha256 = "99f893e30497a4b66842821bac316386f7bd5c4f47ad35c9073ef089aa33af32";
    }
    {
      name = "zipp";
      version = "4.1.1";
      filename = "zipp-4.1.1-py3-none-any.whl";
      url = "https://files.pythonhosted.org/packages/b5/98/df615823cd9419131ce19fba00de53a663794369e198aade064a244b385d/zipp-4.1.1-py3-none-any.whl";
      sha256 = "8979f52d874162f485ff2981e3891f3a3317b7a3dd43ff1e1775b9304f307a9c";
    }
  ];
  requirements = pkgs.writeText "iopaint-requirements.txt"
    (pkgs.lib.concatMapStringsSep "\n" (source: "${source.name}==${source.version}") sources);
  wheelhouse = pkgs.linkFarm "iopaint-wheelhouse" (map (source: {
    name = source.filename;
    path = pkgs.fetchurl {
      inherit (source) url sha256;
    };
  }) sources);
  installer = pkgs.python311.withPackages (ps: [ ps.pip ]);
  iopaint = pkgs.stdenvNoCC.mkDerivation {
    pname = "iopaint";
    version = "1.6.0";
    dontUnpack = true;
    # Binary wheels rely on their original, transitive $ORIGIN RPATHs.
    dontPatchELF = true;
    dontStrip = true;
    nativeBuildInputs = [ pkgs.makeWrapper ];

    installPhase = ''
      runHook preInstall
      ${pkgs.python311}/bin/python -m venv --without-pip "$out"
      ${installer}/bin/python -m pip --python "$out/bin/python" install \
        --no-index --no-deps --no-compile --no-cache-dir \
        --find-links=${wheelhouse} --requirement ${requirements}

      # Pillow 9, required by IOPaint, loads AVIF through its plugin.
      cat > "$out/${pkgs.python311.sitePackages}/sitecustomize.py" <<'PY'
import pillow_avif.AvifImagePlugin
PY
      wrapProgram "$out/bin/iopaint" \
        --set PYTHONNOUSERSITE 1 \
        --prefix LD_LIBRARY_PATH : "/run/opengl-driver/lib:${libPath}"
      runHook postInstall
    '';

    doInstallCheck = true;
    installCheckPhase = ''
      runHook preInstallCheck
      export LD_LIBRARY_PATH="${libPath}"
      "$out/bin/python" -m pip check
      "$out/bin/python" - <<'PY'
from PIL import Image
import torch
import torchvision
import iopaint
assert Image.registered_extensions().get(".avif") == "AVIF"
assert torch.__version__ == "2.11.0+cu128"
assert torchvision.__version__ == "0.26.0+cu128"
PY
      "$out/bin/iopaint" --help >/dev/null
      runHook postInstallCheck
    '';

    meta = {
      description = "IOPaint with a pinned CUDA Python environment";
      homepage = "https://github.com/Sanster/IOPaint";
      license = pkgs.lib.licenses.asl20;
      platforms = [ "x86_64-linux" ];
      mainProgram = "iopaint";
    };
  };

  # Identify the API before reusing a listener; an HTTP 200 at / is insufficient.
  # Exit codes: 0 = IOPaint, 1 = free port, 2 = occupied/unresponsive/invalid.
  iopaintProbe = pkgs.writeText "iopaint-probe.py" ''
    import http.client
    import json
    import sys

    def probe(port):
        connection = http.client.HTTPConnection("127.0.0.1", port, timeout=2)
        try:
            try:
                connection.connect()
            except ConnectionRefusedError:
                return 1
            connection.request("GET", "/api/v1/server-config")
            response = connection.getresponse()
            if response.status != 200:
                return 2
            config = json.loads(response.read(1024 * 1024))
            if not isinstance(config, dict):
                return 2
            lists = ("plugins", "modelInfos", "samplers", "removeBGModels")
            flags = ("enableControlnet", "enableFileManager", "isDesktop")
            valid = (all(isinstance(config.get(key), list) for key in lists)
                     and all(type(config.get(key)) is bool for key in flags))
            return 0 if valid else 2
        except (OSError, ValueError, http.client.HTTPException):
            return 2
        finally:
            connection.close()

    if __name__ == "__main__":
        try:
            port = int(sys.argv[1])
            code = probe(port) if 1 <= port <= 65535 else 2
        except (IndexError, ValueError):
            code = 2
        raise SystemExit(code)
  '';

  # IOPaint
  iopaint-gpu = pkgs.writeShellApplication {
    name = "iopaint-gpu";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
    APP_DIR="$HOME/.local/share/iopaint-gpu-py311"
    PORT="''${IOPAINT_PORT:-8080}"
    MODEL="''${IOPAINT_MODEL:-lama}"
    URL="http://127.0.0.1:$PORT"
    SERVER_PID=""
    BROWSER_PROFILE=""
    LOG="$APP_DIR/iopaint-gpu.log"
    IOPAINT_DEVICE="''${IOPAINT_DEVICE:-cuda}"

    cleanup() {
      if [ -n "$SERVER_PID" ] && kill -0 "$SERVER_PID" 2>/dev/null; then
        kill "$SERVER_PID" 2>/dev/null || true
        wait "$SERVER_PID" 2>/dev/null || true
      fi
      if [ -n "$BROWSER_PROFILE" ]; then
        rm -rf "$BROWSER_PROFILE"
      fi
    }

    trap cleanup EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM

    mkdir -p "$APP_DIR"
    exec >>"$LOG" 2>&1
    echo "[$(date -Is)] starting IOPaint ${iopaint.version}"
    cd "$APP_DIR"

    open_existing() {
      echo "iopaint is already listening at $URL; opening existing UI"
      ${pkgs.xdg-utils}/bin/xdg-open "$URL" >/dev/null 2>&1 || true
      exit 0
    }

    probe_iopaint() {
      ${pkgs.python3}/bin/python3 ${iopaintProbe} "$PORT"
    }

    if probe_iopaint; then
      open_existing
    else
      probe_status=$?
      if [ "$probe_status" -ne 1 ]; then
        echo "Port $PORT is unavailable or is not a ready IOPaint server; check it or choose another IOPAINT_PORT."
        exit 1
      fi
    fi

    ${iopaint}/bin/iopaint start \
      --model="$MODEL" \
      --device="$IOPAINT_DEVICE" \
      --host=127.0.0.1 \
      --port="$PORT" &
    SERVER_PID="$!"

    READY=0
    deadline=$((SECONDS + 120))
    while [ "$SECONDS" -lt "$deadline" ]; do
      if ! kill -0 "$SERVER_PID" 2>/dev/null; then
        wait "$SERVER_PID"
        exit $?
      fi
      if probe_iopaint; then
        READY=1
        break
      fi
      sleep 1
    done

    if [ "$READY" != "1" ]; then
      echo "server did not become ready at $URL"
      exit 1
    fi

    open_browser_and_wait() {
      BROWSER_PROFILE="$(mktemp -d -t iopaint-browser.XXXXXX)"
      DEFAULT_BROWSER="$(${pkgs.xdg-utils}/bin/xdg-settings get default-web-browser 2>/dev/null || true)"
      BROWSER_PID=""

      run_browser() {
        case "$1" in
          firefox|librewolf)
            "$1" --new-instance --profile "$BROWSER_PROFILE" --new-window "$URL" &
            BROWSER_PID="$!"
            return 0
            ;;
          chromium|google-chrome-stable|google-chrome|brave|brave-browser|vivaldi|vivaldi-stable)
            "$1" \
              --user-data-dir="$BROWSER_PROFILE" \
              --app="$URL" \
              --no-first-run \
              --no-default-browser-check \
              --disable-vulkan &
            BROWSER_PID="$!"
            return 0
            ;;
        esac
        return 1
      }

      BROWSER=""
      case "$DEFAULT_BROWSER" in
        *firefox*) BROWSER="firefox" ;;
        *librewolf*) BROWSER="librewolf" ;;
        *chromium*) BROWSER="chromium" ;;
        *google-chrome*) BROWSER="google-chrome-stable" ;;
        *brave*) BROWSER="brave" ;;
        *vivaldi*) BROWSER="vivaldi" ;;
      esac

      if [ -n "$BROWSER" ] && command -v "$BROWSER" >/dev/null 2>&1 && run_browser "$BROWSER"; then
        wait "$BROWSER_PID" 2>/dev/null || true
        return 0
      fi

      for BROWSER in firefox librewolf chromium google-chrome-stable google-chrome brave brave-browser vivaldi vivaldi-stable; do
        if command -v "$BROWSER" >/dev/null 2>&1 && run_browser "$BROWSER"; then
          wait "$BROWSER_PID" 2>/dev/null || true
          return 0
        fi
      done

      echo "no supported browser found in PATH, falling back to xdg-open"
      ${pkgs.xdg-utils}/bin/xdg-open "$URL" >/dev/null 2>&1 || true
      wait "$SERVER_PID" 2>/dev/null || true
    }

    open_browser_and_wait
    '';
  };

  # IOPaint icon
  iopaint-gpu-icon = pkgs.writeTextFile {
    name = "iopaint-gpu-icon";
    destination = "/share/icons/hicolor/scalable/apps/iopaint-gpu.svg";
    text = ''
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128">
        <defs>
          <linearGradient id="bg" x1="16" y1="112" x2="112" y2="16" gradientUnits="userSpaceOnUse">
            <stop stop-color="#2d2a55"/>
            <stop offset="1" stop-color="#7c5cff"/>
          </linearGradient>
          <linearGradient id="brush" x1="42" y1="88" x2="95" y2="35" gradientUnits="userSpaceOnUse">
            <stop stop-color="#f6d365"/>
            <stop offset="1" stop-color="#fda085"/>
          </linearGradient>
        </defs>
        <rect width="128" height="128" rx="28" fill="url(#bg)"/>
        <path d="M31 90c11 8 25 7 34-2 6-6 5-17-3-22-9-6-20-1-24 9-2 5-4 10-7 15Z" fill="#ffffff" opacity="0.92"/>
        <path d="M58 70 91 37c6-6 15 3 9 9L67 79c-4 4-13-5-9-9Z" fill="url(#brush)"/>
        <circle cx="90" cy="38" r="7" fill="#fff3b0" opacity="0.95"/>
        <path d="M35 31h29M35 45h18M81 86h16" stroke="#ffffff" stroke-width="8" stroke-linecap="round" opacity="0.75"/>
      </svg>
    '';
  };

  # IOPaint desktop entry
  iopaint-gpu-desktop = pkgs.makeDesktopItem {
    name = "iopaint-gpu";
    desktopName = "IOPaint GPU";
    genericName = "AI image inpainting";
    comment = "Start IOPaint with CUDA support and open the web interface";
    exec = "${iopaint-gpu}/bin/iopaint-gpu";
    icon = "iopaint-gpu";
    terminal = false;
    categories = [ "Graphics" "Photography" ];
  };
in
{
  # IOPaint packages
  home.packages = [
    iopaint-gpu
    iopaint-gpu-desktop
    iopaint-gpu-icon
  ];
}
