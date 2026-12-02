############################################
# INITIALIZE LAB PARAMETERS AND VARIABLES  #
############################################
INFRA_DIR=/home/codespace/seis745-dle-labs/infra-ec2
source ${INFRA_DIR}/lab-params.sh

############################################
# CONNECT TO EC2 INSTANCE                  #
############################################
EC2_DNS=`aws ec2 describe-instances --filters "Name=tag:Name,Values=${LAB_EC2_NAME}" "Name=instance-state-name,Values=running" --query 'Reservations[*].Instances[*].PublicDnsName | [0] | [0]' --output text`
echo $EC2_DNS > ec2-dns.txt

ssh -i "${LAB_KEY_FILE}" "ec2-user@${EC2_DNS}"


############################################
# INSTALL ELK STACK                        #
############################################
# Map ports 5601 (Kibana), 9200 (ElasticSearch), and 5044 (Logstash)

#Install and start ElasticSearch
sudo su root
rpm -i https://artifacts.elastic.co/downloads/elasticsearch/elasticsearch-7.6.2-x86_64.rpm
chkconfig --add elasticsearch
service elasticsearch start

# Wait for elasticsearch to be up and running
curl localhost:9200

# Install and start Kibana
rpm -i https://artifacts.elastic.co/downloads/kibana/kibana-7.6.2-x86_64.rpm
echo "server.host: 0.0.0.0" >> /etc/kibana/kibana.yml
chkconfig --add kibana
service kibana start

TOKEN=`curl -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600"`
EC2_DNS=`curl -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/public-hostname`

echo "Kibana URL - http://${EC2_DNS}:5601"

# Access Kibana on port 5601 of your EC2 Instance before moving on.

# Removed metricbeat setup due to last minute issues

# https://www.elastic.co/guide/en/kibana/6.8/tutorial-load-dataset.html
# Download some sample data, including the Shakespeare full-text dataset:
mkdir /home/ec2-user/sample-data
cd /home/ec2-user/sample-data
wget https://download.elastic.co/demos/kibana/gettingstarted/8.x/shakespeare.json

ls -l

# Stop here and create the mapping in your Kibana Dev Console. 

# Load the Shakespeare dataset:
curl -s -H 'Content-Type: application/x-ndjson' -XPOST 'http://localhost:9200/shakespeare/_bulk?pretty' --data-binary @shakespeare.json > shakespeare-response.json
