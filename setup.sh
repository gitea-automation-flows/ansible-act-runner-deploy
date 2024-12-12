mkdir data

echo "Dont forget: "
echo "cp root-cert for gitea to /usr/local/share/ca-certificates/."
echo "openssl x509 -in root-cert.pem -inform PEM -out root-cert.crt"
echo "sudo dpkg-reconfigure ca-certificates"
echo ""
echo "Set all parameters in this file"
echo ""
echo "To generate config.yaml, run: "
echo "docker run --entrypoint="" --rm -it gitea/act_runner:latest act_runner generate-config > config.yaml" 
echo "and finally, run: "
echo "docker-compose up -d "


export INSTANCE_URL=
export REGISTRATION_TOKEN=
export RUNNER_NAME= 
export RUNNER_LABELS= 
