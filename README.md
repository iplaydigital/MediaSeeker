# Media Seeker

A responsive, bilingual media intelligence dashboard prototype. The figures shown are illustrative sample data, not live analytics.

Open `index.html` in a browser, or run a local static server:

```sh
python3 -m http.server 8000
```

## Deploy to Plesk

Media Seeker is a static website: it needs no Node.js, PHP, database, build step, or Plesk extension. A domain/subscription, an existing web hosting document root, and a working web server are still required. Fonts use Google Fonts and fall back to local fonts if unavailable.

### One-command deployment over SSH

1. In Plesk, create or select the domain and enable hosting and SSH access for its subscription system user. Check the actual **Document root** in the domain's hosting settings; it may differ from `httpdocs`. Configure DNS and HTTPS separately in Plesk.
2. Upload or clone this repository somewhere outside the document root, then sign in as the subscription system user. From the repository directory, run (replace the path with the actual document root):

   ```sh
   bash deploy/plesk-deploy.sh /var/www/vhosts/example.com/httpdocs
   ```

The command copies `index.html`, `style.css`, and `script.js`, backing up existing versions to a private timestamped directory under `~/.mediaseeker-backups`. It does not remove other files, change server configuration, install software, or modify DNS or certificates. It rejects root execution and symlink targets; the subscription user must have write access to the document root and their home directory. If a copy fails, it attempts to restore files already changed. Check the output for the backup location. To restore, copy the desired backed-up files back to the document root; files that did not previously exist should be removed manually if necessary.

Alternatively, upload the three website files directly to the document root using Plesk File Manager. To automatically redeploy on future Git pushes, use Plesk's Git extension and its automatic deployment/webhook feature if available on your hosting plan. Configure it in Plesk using your repository and document root; availability and authentication depend on your provider. Do not put credentials in this repository. Plesk's Git deployment can manage the files itself, so the SSH script is not needed for that method.

These instructions prepare deployment but do not configure a remote server automatically without access to it. The dashboard displays demonstration data only.
