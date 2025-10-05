# Maintainer: ekojs999 <ekojs999@archlinux.local>

pkgname=sendTelegram
pkgver=1.0
pkgrel=1
pkgdesc="Simple Telegram message sender CLI utility"
arch=('any')
url="https://github.com/ekojs888/sendTelegram.git"
license=('GPL')
depends=('bash' 'curl')
install=
source=("sendTelegram.sh")
sha256sums=('SKIP')

package() {
    install -Dm755 "$srcdir/sendTelegram.sh" "$pkgdir/usr/bin/sendTelegram"
    install -Dm644 /dev/null "$pkgdir/etc/sendTelegram.conf"
    echo "TOKEN=your_bot_token_here" > "$pkgdir/etc/sendTelegram.conf"
    echo "TO=123456789" >> "$pkgdir/etc/sendTelegram.conf"
}
