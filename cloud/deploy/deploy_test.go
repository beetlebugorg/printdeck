package deploy

import (
	"bufio"
	"crypto/sha256"
	"encoding/hex"
	"strings"
	"testing"
)

// The copy of the project menu of the site kit must match its pin (web/assets/kit/MENU-PIN), and
// each page with the menu of the kit must load the copy from its own origin.
func TestKitMenuPin(t *testing.T) {
	pin, err := Web.ReadFile("web/assets/kit/MENU-PIN")
	if err != nil {
		t.Fatal(err)
	}
	n := 0
	sc := bufio.NewScanner(strings.NewReader(string(pin)))
	for sc.Scan() {
		line := sc.Text()
		if line == "" || strings.HasPrefix(line, "#") {
			continue
		}
		f := strings.Fields(line)
		if len(f) != 2 {
			t.Fatalf("MENU-PIN: bad line %q", line)
		}
		data, err := Web.ReadFile("web/assets/kit/" + f[0])
		if err != nil {
			t.Fatal(err)
		}
		sum := sha256.Sum256(data)
		if got := hex.EncodeToString(sum[:]); got != f[1] {
			t.Errorf("%s: SHA-256 %s, pin %s: run deploy/sync-kit-menu.sh", f[0], got, f[1])
		}
		n++
	}
	if n != 2 {
		t.Errorf("MENU-PIN has %d files, want menu.js and menu.html", n)
	}
	for _, page := range []string{"web/index.html", "web/assets/public.html", "web/assets/share.html"} {
		data, err := Web.ReadFile(page)
		if err != nil {
			t.Fatal(err)
		}
		if !strings.Contains(string(data), `<script src="/assets/kit/menu.js" defer></script>`) {
			t.Errorf("%s does not load /assets/kit/menu.js", page)
		}
	}
}
