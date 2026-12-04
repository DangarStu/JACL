# JACL on the Dangar Marine VM

How https://jacl.dangarmarine.com.au/ is served. The VM (134.199.154.142)
also hosts the Dangar Marine guide and Wryter, whose Apache configs live in
their own repos (`outboard/deploy/`, `wryter/etc/`).

| On the VM | In this repo |
|---|---|
| `conf-enabled/jacl.conf` (server-wide: `/jacl/` fcgi, `/www/`, `/include/`, `/images/`) | `etc/jacl-apache.conf` |
| `sites-enabled/000-default.conf` (port 80, redirects JACL to HTTPS) | `etc/dangarmarine/000-default.conf` |
| `sites-enabled/jacl-ssl.conf` (port 443) | `etc/dangarmarine/jacl-ssl.conf` |
| `/var/www/html/robots.txt` (keeps crawlers off `?command=` URLs) | not in git |
| `sites-enabled/offside.conf` (port 80 for offside.dangarmarine.com.au) | `etc/dangarmarine/offside.conf` |
| `sites-enabled/offside-ssl.conf` (OFFSIDE at the root of its own subdomain) | `etc/dangarmarine/offside-ssl.conf` |

The two files here are copies of the live ones, with a comment added at the
top, so they're a record rather than something to install unchanged. Copy
a changed one back with:

    scp etc/dangarmarine/jacl-ssl.conf stuart@dmsyd1.dangarmarine.com.au:
    ssh -t stuart@dmsyd1.dangarmarine.com.au 'sudo cp ~/jacl-ssl.conf /etc/apache2/sites-available/ && sudo apache2ctl configtest && sudo systemctl reload apache2'

Note that `000-default.conf` has no `ServerName`, so it's the catch-all for
port 80: any host no other vhost names lands on the JACL pages. Before
another site becomes the default, JACL needs its own port-80 vhost with
`ServerName jacl.dangarmarine.com.au`, and the server-wide aliases in
`jacl.conf` should move inside JACL's vhosts.

## OFFSIDE's subdomain

`offside.conf` and `offside-ssl.conf` are the source for the live files,
not just a record. `setup-offside-site.sh` installs them, getting the certificate in between (the HTTPS site can't
load until it exists). It needs the DNS A record for `offside` pointing at
the VM first. To run it without a checkout on the VM, copy the files over
and run it there:

    scp etc/dangarmarine/offside*.conf etc/dangarmarine/setup-offside-site.sh stuart@dmsyd1.dangarmarine.com.au:
    ssh -t stuart@dmsyd1.dangarmarine.com.au 'sudo sh ~/setup-offside-site.sh'

The app was called BASTRD and served from bastrd.dangarmarine.com.au until
it was renamed. That name's DNS record, sites and certificate have been
removed.

## Deploying OFFSIDE

`deploy-offside.sh` pulls master into the VM's checkout and runs `configure`
and `make apache`, leaving the live data alone. It's installed as
`/usr/local/sbin/deploy-offside`, root-owned, and a sudoers rule lets the
stuart account run just that without a password:

    ssh dmsyd1 'sudo -n /usr/local/sbin/deploy-offside'

The installed copy isn't run from the checkout on purpose (anything that could
change it would get root). After changing the script, reinstall it from a
checkout on the VM; the script's header has the command.

## Backups

OFFSIDE's data is only the `offside-*.csv` files in
`/usr/local/jacl/projects/data`. `backup-offside.sh` pulls them down to
`~/Backups/OFFSIDE/<date>/` on Stuart's Mac, keeping 30 days, run nightly at
2:30am (or on next wake) by the launchd job in
`au.com.dangarmarine.offside-backup.plist`, which says how to install it. The
log is `~/Library/Logs/offside-backup.log`. To restore a file, copy it back
into the data folder (the stuart account can write there without sudo):

    scp ~/Backups/OFFSIDE/<date>/offside-fixtures.csv stuart@dmsyd1.dangarmarine.com.au:/usr/local/jacl/projects/data/
