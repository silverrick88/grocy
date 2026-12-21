#!/bin/bash
set -eux
volume=$(docker volume create)
trap 'docker rm -f grocy-ci-$$ || true; docker volume rm "$volume"' EXIT
start() {
  docker run -d --name grocy-ci-$$ -v "$volume:/config" -p 127.0.0.1:9192:80 "$1"
  curl -fsSL --retry 15 --retry-delay 2 --retry-all-errors --max-time 8 http://127.0.0.1:9192/ -o /tmp/home || { docker logs grocy-ci-$$; exit 1; }
  grep -qi 'password' /tmp/home || { head -c 500 /tmp/home; exit 1; }
  docker exec grocy-ci-$$ test -s /config/data/grocy.db
}
start "${1:-candidate}"
docker exec grocy-ci-$$ sh -c 'echo "/* retained */" > /config/data/custom_css.css'
docker stop grocy-ci-$$
docker rm grocy-ci-$$
start candidate
docker exec grocy-ci-$$ grep -q retained /config/data/custom_css.css
docker exec grocy-ci-$$ php -r '$db=new PDO("sqlite:/config/data/grocy.db"); if ($db->query("pragma integrity_check")->fetchColumn() !== "ok") exit(1);'
