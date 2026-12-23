### Installing or updating

```bash
curl -fsL "https://raw.githubusercontent.com/{{ repo }}/{{ tag }}/remote_install.sh" | /bin/bash -s -- {{ tag }}
```

This installs exactly {{ tag }}. Your scripts in `/data/on_boot.d` are left alone.

No internet access on the gateway? Download `install.sh` and `udm-boot.service` below, then follow the [offline install](https://github.com/{{ repo }}/blob/{{ tag }}/README.md#offline-install) steps.

{{ changelog }}
