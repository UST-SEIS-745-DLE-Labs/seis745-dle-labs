# Introduction

In this lab you will be installing Elasticsearch, Kibana and Metricbeat on an Amazon EC2 instance. You will then run some sample queries on Elasticsearch. We will not need an EMR cluster for this lab.

## Pre-requisites

You should have a Codespace environment up and running **in your
browser** with the following git repository cloned and open:
https://github.com/UST-SEIS-745-DLE-Labs/seis745-dle-labs.

Additionally, you should be familiar with the infrastructure as code and
lab conventions we have used previously in class. When running the lab
you will be interactively copying lines from bash scripts and pasting
them into your bash terminal. Pay attention to the code you are
executing and the output as you automate infrastructure
deployment in AWS.

## Section 1: Clone or pull git repository and stand up lab infrastructure

Complete all steps within setup-docs to ensure your AWS lab environment is up and running, your GitHub Codespace is running and accessible in your browser, and you have either cloned ('git clone' in the CLI or command pallete) or pulled the latest changes ('git pull').  The repository url is [**https://github.com/UST-SEIS-745-DLE-Labs/seis745-dle-labs**](https://github.com/UST-SEIS-745-DLE-Labs/seis745-dle-labs)

The directory for this particular lab is **lab-10-elastic-setup**.

## Section 2: Deploy lab infrastructure

Infrastructure is managed in a separate repo folder for reusability.  This lab relies on the **infra-ec2** folder.  Follow instructions in infra-ec2/README.md (open in GitHub or Open Preview in VS Code / Codespace) to deploy necessary lab infrastructure.


## Section 3: Open an SSH session with your running EC2 instance and install the Elastic stack

1.  <img src="./media/image2.png" style="width:7.47917in;height:2.42639in" alt="A screenshot of a computer Description automatically generated" />Connect to your EC2 instance by running the following commands:

2.  For the next few steps, copy/paste relevant commands from the elk_lab.sh file included in this lab. We will start by installing elasticsearch and starting it as a service.

> <img src="./media/image3.png" style="width:5.30039in;height:4.44984in" alt="A screenshot of a computer Description automatically generated" />

3.  Wait for elasticsearch to be up and running. To test that the Elasticsearch daemon is up and running, try sending a request to elasticsearch on port 9200.

> <img src="./media/image4.png" style="width:4.53866in;height:3.80113in" alt="A screenshot of a computer Description automatically generated" />

4.  Next, we will install and start Kibana.

> <img src="./media/image5.tiff" style="width:6.5in;height:0.78819in" />

5.  Wait two minutes until Kibana is up. Check this in your web browser at the URL printed to standard out.  It should look something like this (with your specific EC2 DNS): <http://ec2-123-231-123-231.compute-1.amazonaws.com:5601> 

6.  Finally, let’s get Metricbeats up and running so that we can analyze some performance dashboards.

> <img src="./media/image6.tiff" style="width:6.5in;height:0.93333in" alt="A screenshot of a cell phone Description automatically generated" />

## Section 4: Access Kibana through your web browser

1.  Next, open the kibana Console through your browser. Use the host name for your instance and port 5601 (e.g., <http://ec2-123-231-123-231.compute-1.amazonaws.com:5601>).

<img src="./media/image7.tiff" style="width:6.5in;height:2.71111in" alt="A screenshot of a social media post Description automatically generated" />

2.  In Kibana, navigate to Dashboard and search for "\[Metricbeat System\] Host overview ECS"

<img src="./media/image8.tiff" style="width:5.5in;height:2.3945in" alt="A screenshot of a cell phone Description automatically generated" />

3.  Explore that dashboard. Note that the dashboards and data are generated from the Metricsbeat agent that we installed on our EC2 instance. It collects data from our EC2 instance and sends it to Elasticsearch / Kibana.

## Section 5: Loading the Shakespeare dataset into Kibana

1.  Navigate to Kibana Dev Tools. The developer console is open by default. The left-hand pane is for editing and submitting search requests while the right-hand pane displays the response.

<img src="./media/image9.png" style="width:5.34375in;height:4.57292in" />

2.  Submit your first Elastic search query. Note that the console syntax looks similar to an HTTP request showing a method (in this case, GET), a URI (\_search) and a search defined in the JSON body. Note that this matches some Kibana-related documents (Kibana uses Elasticsearch as a backend document store).

> GET /\_search
>
> {
>
> "query": {
>
> "match_all": {}
>
> }
>
> }

3.  Let's query all indices that are available to see the data we have to work with:

> GET /\_cat/indices
>
> <img src="./media/image10.png" style="width:6.5in;height:1.27083in" />

4.  Wow, that's not very interesting. Navigate to the command terminal for your ec2 instance and let's download Shakespeare lines. Note that this roughly follows instructions posted here: [<u>https://www.elastic.co/guide/en/kibana/6.8/tutorial-load-dataset.html</u>](https://www.elastic.co/guide/en/kibana/6.8/tutorial-load-dataset.html).

> <img src="./media/image11.png" style="width:6.5in;height:1.21875in" />
>
> <img src="./media/image12.png" style="width:5.19792in;height:0.5625in" />

5.  Back in the Kibana Dev Tools Console create the following mapping for the Shakespeare dataset. Note that each document contains the speaker, the name of the play, a line ID, and a speech number. Implicitly each entry also includes a full-text property called "text_entry".

> PUT /shakespeare
>
> {
>
> "mappings": {
>
> "properties": {
>
> "speaker": {"type": "keyword"},
>
> "play_name": {"type": "keyword"},
>
> "line_id": {"type": "integer"},
>
> "speech_number": {"type": "integer"}
>
> }
>
> }
>
> }

**\**

6.  After creating the mapping, your output should look like the following:

<img src="./media/image13.png" style="width:6.5in;height:2.52083in" />

7.  Run your index query again to verify that the new index was created:

> GET /\_cat/indices
>
> <img src="./media/image14.png" style="width:6.5in;height:1.41667in" />

8.  Back in your shell session, leverage the Elasticsearch bulk API to load the Shakespeare data (this command is included in this lab's bash file):.

<img src="./media/image15.png" style="width:6.5in;height:0.4375in" />

9.  Query indices one last time to verify that the Shakespeare data was loaded:

> GET /\_cat/indices
>
> <img src="./media/image16.png" style="width:6.5in;height:1.22917in" />

**<u>Section 3: Querying the Shakespeare dataset</u>**

1.  Perform another 'match all' query from the Kibana Dev Tools Console, this time specifically on the Shakespeare index:

> GET /shakespeare/\_search
>
> {
>
> "query": {
>
> "match_all": {}
>
> }
>
> }
>
> <img src="./media/image17.png" style="width:6.5in;height:4.14444in" />You'll see some search metrics at the top, but we're most interested in seeing some sample data in the "hits" collection:

2.  Next, get a distinct list of play names and document count (in this case, document count is the number of lines):

> GET shakespeare/\_search
>
> {
>
> "size":"0",
>
> "aggs" : {
>
> "distinct_play" : {
>
> "terms" : { "field" : "play_name" }
>
> }
>
> }
>
> }
>
> <img src="./media/image18.png" style="width:6.5in;height:5.32292in" />

3.  Let's filter down to just lines from Othello and get a sample:

> GET /\_search
>
> {
>
> "query": {
>
> "bool": {
>
> "filter": \[
>
> { "term": { "play_name": "Othello" }}
>
> \]
>
> }
>
> }
>
> }
>
> <img src="./media/image19.png" style="width:7.84375in;height:2.51181in" />

4.  And filter even further to match Othello lines that match the query string "beware of jealousy". You will see a ranked and scored list of documents returned:

> GET /\_search
>
> {
>
> "query": {
>
> "bool": {
>
> "must": \[
>
> {"match": {"text_entry": "beware of jealousy"}}
>
> \],
>
> "filter": \[
>
> { "term": { "play_name": "Othello" }}
>
> \]
>
> }
>
> }
>
> }
>
> <img src="./media/image20.png" style="width:7.46111in;height:2.80208in" />

5.  Next, let's' try to find a line directed at a prominent Othello character, "Desdamona".

> GET /\_search
>
> {
>
> "query": {
>
> "bool": {
>
> "must": \[
>
> {"match": {"text_entry": "desdamona"}}
>
> \],
>
> "filter": \[
>
> { "term": { "play_name": "Othello" }}
>
> \]
>
> }
>
> }
>
> }
>
> <img src="./media/image21.png" style="width:6.5in;height:3.19792in" />

6.  Uh oh, Elasticsearch did not find any matching documents! Turns out we misspelled "Desdemona". Rather than fixing our mistake, let's simply tweak the query to allow fuzzy searching. We'll allow a result that is two edits removed to match our query terms:

> GET /\_search
>
> {
>
> "query": {
>
> "bool": {
>
> "should": \[
>
> {"fuzzy": { "text_entry": {
>
> "value": "desdamona",
>
> "fuzziness": 2}}}
>
> \],
>
> "filter": \[
>
> { "term": { "play_name": "Othello" }}
>
> \]
>
> }
>
> }
>
> <img src="./media/image22.png" style="width:7.4375in;height:4.01736in" />}

7.  Spoiler alert on this one. Let's try to find out if Desdemona survives the play. We will construct a query in natural language terms asking whether Desdemona is alive or dead.

GET /\_search

{

"query": {

"bool": {

"must": \[

{"match": {"text_entry": "is desdemona alive or dead"}}

\],

"filter": \[

{ "term": { "play_name": "Othello" }}

\]

}

}

<img src="./media/image23.png" style="width:8.07986in;height:3.80208in" />}

8.  Looks like Desdemona doesn't make it (her father doesn't fare any better based on the matches returned). Let's look at a different way of searching for the same information: a proximity query. In this case, we look for the terms "Desdomenda" and "dead" within two terms of each other levering a query_string search:

> GET /\_search
>
> {
>
> "query": {
>
> "bool": {
>
> "must": \[
>
> {
>
> "query_string": {
>
> "query": "\\desdemona dead\\~2",
>
> "default_field": "text_entry"
>
> }}\],
>
> "filter": \[
>
> { "term": { "play_name": "Othello" }}
>
> \]
>
> }
>
> }
>
> <img src="./media/image24.png" style="width:6.61458in;height:4.37083in" />}

## Conclusion

In this lab, you installed Elasticsearch,Kibana and Metricbeats on your instance running in Amazon's Elastic Compute Cloud and created firewall rules so that you could access the kibana Console from your PC. You then saw a Metricbeats dashboard in action to show how Kibana can be used for IT monitoring. Finally, you leveraged full-text queries and the Shakespeare dataset to get hands-on experience with common search capabilities.
