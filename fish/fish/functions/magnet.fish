function magnet --description "Search The Pirate Bay and print magnet links with size, quality, seeders"
    if test (count $argv) -eq 0
        echo "Usage: magnet <search terms>"
        echo "Example: magnet Silo S03E05"
        return 1
    end

    set -l query (string join " " $argv | string replace -a " " "+")
    curl -s "https://apibay.org/q.php?q=$query&cat=0" | python3 -c "
import sys, json
data = json.load(sys.stdin)
if isinstance(data, dict) and data.get('id') == '0':
    print('No results')
    sys.exit(0)
for r in data:
    size_b = int(r['size'])
    if size_b > 1073741824:
        size = f'{size_b/1073741824:.1f}GB'
    elif size_b > 1048576:
        size = f'{size_b/1048576:.0f}MB'
    else:
        size = f'{size_b/1048576:.1f}MB'
    s = r['seeders']
    name = r['name']
    mag = f'magnet:?xt=urn:btih:{r[\"info_hash\"]}&dn={r[\"name\"]}&tr=udp://tracker.opentrackr.org:1337&tr=udp://tracker.openbittorrent.com:80'
    print(f'[{s}S] {size} | {name}')
    print(mag)
    print()
"
end