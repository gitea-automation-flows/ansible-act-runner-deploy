mkdir data

echo "Dont forget: "
echo "Update /etc/hosts with hosts for atleast gitea."
echo ""
echo "IF APPLICABLE: cp root-cert for gitea to /usr/local/share/ca-certificates/. , then run"
echo "openssl x509 -in root-cert.pem -inform PEM -out root-cert.crt"
echo "sudo dpkg-reconfigure ca-certificates"
echo ""
echo "3) Set all parameters in this file"
echo ""
echo "4) To generate config.yaml, run: "
echo "docker run --entrypoint="" --rm -it gitea/act_runner:latest act_runner generate-config > config.yaml" 
echo "5) finally, run: "
echo "docker-compose up -d "


export INSTANCE_URL=https://gitea.velvetguy.se
export REGISTRATION_TOKEN=THhZupUw3s2Aup9bv5aFflrwZox3zdAJEODb7k97
export RUNNER_NAME=pi5
export RUNNER_LABELS=portainer,gitea,pi5,casaos
