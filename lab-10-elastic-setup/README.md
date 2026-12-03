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

1.  Connect to your EC2 instance by running the following commands:

> <img src="./media/image2.png" alt="A screenshot of a computer Description automatically generated" />

2.  For the next few steps, copy/paste relevant commands from the start-elastic-kibana-beats.sh file included in this lab. We will start by installing elasticsearch and starting it as a service.

> <img src="./media/image3.png" alt="A screenshot of a computer Description automatically generated" />

3.  Wait for elasticsearch to be up and running. To test that the Elasticsearch daemon is up and running, try sending a request to elasticsearch on port 9200.

> <img src="./media/image4.png" alt="A screenshot of a computer Description automatically generated" />

4.  Next, we will install and start Kibana.

> <img src="./media/image5.png"  />

## Section 4: Access Kibana through your web browser

1.  Wait until Kibana is up, then open the kibana Console through your browser. Use the host name for your instance and port 5601 (e.g., <http://ec2-123-231-123-231.compute-1.amazonaws.com:5601>).

<img src="./media/image7.png" alt="A screenshot of a social media post Description automatically generated" />

## Section 5: Loading the Shakespeare dataset into Kibana

1.  Navigate to Kibana Dev Tools. The developer console is open by default. The left-hand pane is for editing and submitting search requests while the right-hand pane displays the response.

<img src="./media/image9.png" style="width:5.34375in;height:4.57292in" />

2.  Submit your first Elastic search query. Note that the console syntax looks similar to an HTTP request showing a method (in this case, GET), a URI (\_search) and a search defined in the JSON body. Note that this matches some Kibana-related documents (Kibana uses Elasticsearch as a backend document store).

```http
GET /_search
{
    "query": {
        "match_all": {}
    }
}
```
3.  Let's query all indices that are available to see the data we have to work with:

```http
GET /_cat/indices
```
> <img src="./media/image10.png" style="width:6.5in;height:1.27083in" />

4.  Wow, that's not very interesting. Navigate to the command terminal for your ec2 instance and let's download Shakespeare lines. Note that this roughly follows instructions posted here: [<u>https://www.elastic.co/guide/en/kibana/6.8/tutorial-load-dataset.html</u>](https://www.elastic.co/guide/en/kibana/6.8/tutorial-load-dataset.html).

> <img src="./media/image11.png"  />


5.  Back in the Kibana Dev Tools Console create the following mapping for the Shakespeare dataset. Note that each document contains the speaker, the name of the play, a line ID, and a speech number. Implicitly each entry also includes a full-text property called "text_entry".

```http
PUT /shakespeare
{
    "mappings": {
        "properties": {
            "speaker": { "type": "keyword" },
            "play_name": { "type": "keyword" },
            "line_id": { "type": "integer" },
            "speech_number": { "type": "integer" }
        }
    }
}
```

6.  After creating the mapping, your output should look like the following:

<img src="./media/image13.png" style="width:6.5in;height:2.52083in" />

7.  Run your index query again to verify that the new index was created:

```http
GET /_cat/indices
```
> <img src="./media/image14.png" style="width:6.5in;height:1.41667in" />

8.  Back in your shell session, leverage the Elasticsearch bulk API to load the Shakespeare data (this command is included in this lab's bash file):.

<img src="./media/image15.png" />

9.  Query indices one last time to verify that the Shakespeare data was loaded:

```http
GET /_cat/indices
```
> <img src="./media/image16.png" style="width:6.5in;height:1.22917in" />

## Section 6: Querying the Shakespeare dataset</u>**

1.  Perform another 'match all' query from the Kibana Dev Tools Console, this time specifically on the Shakespeare index:

```http
GET /shakespeare/_search
{
    "query": {
        "match_all": {}
    }
}
```
> <img src="./media/image17.png" style="width:6.5in;height:4.14444in" />You'll see some search metrics at the top, but we're most interested in seeing some sample data in the "hits" collection:

2.  Next, get a distinct list of play names and document count (in this case, document count is the number of lines):

```http
GET shakespeare/_search
{
    "size": "0",
    "aggs": {
        "distinct_play": {
            "terms": {
                "field": "play_name"
            }
        }
    }
}
```
> <img src="./media/image18.png" style="width:6.5in;height:5.32292in" />

3.  Let's filter down to just lines from Othello and get a sample:

```http
GET /_search
{
    "query": {
        "bool": {
            "filter": [
                {
                    "term": {
                        "play_name": "Othello"
                    }
                }
            ]
        }
    }
}
```
> <img src="./media/image19.png" style="width:7.84375in;height:2.51181in" />

4.  And filter even further to match Othello lines that match the query string "beware of jealousy". You will see a ranked and scored list of documents returned:

```http
GET /_search
{
    "query": {
        "bool": {
            "must": [
                {
                    "match": {
                        "text_entry": "beware of jealousy"
                    }
                }
            ],
            "filter": [
                {
                    "term": {
                        "play_name": "Othello"
                    }
                }
            ]
        }
    }
}
```
> <img src="./media/image20.png" style="width:7.46111in;height:2.80208in" />

5.  Next, let's' try to find a line directed at a prominent Othello character, "Desdamona".

```http
GET /_search
{
    "query": {
        "bool": {
            "must": [
                {
                    "match": {
                        "text_entry": "desdamona"
                    }
                }
            ],
            "filter": [
                {
                    "term": {
                        "play_name": "Othello"
                    }
                }
            ]
        }
    }
}
```
> <img src="./media/image21.png" style="width:6.5in;height:3.19792in" />

6.  Uh oh, Elasticsearch did not find any matching documents! Turns out we misspelled "Desdemona". Rather than fixing our mistake, let's simply tweak the query to allow fuzzy searching. We'll allow a result that is two edits removed to match our query terms:

```http
GET /_search
{
    "query": {
        "bool": {
            "should": [
                {
                    "fuzzy": {
                        "text_entry": {
                            "value": "desdamona",
                            "fuzziness": 2
                        }
                    }
                }
            ],
            "filter": [
                {
                    "term": {
                        "play_name": "Othello"
                    }
                }
            ]
        }
    }
}
```
> <img src="./media/image22.png" style="width:7.4375in;height:4.01736in" />}

7.  Spoiler alert on this one. Let's try to find out if Desdemona survives the play. We will construct a query in natural language terms asking whether Desdemona is alive or dead.

```http
GET /_search
{
    "query": {
        "bool": {
            "must": [
                {
                    "match": {
                        "text_entry": "is desdemona alive or dead"
                    }
                }
            ],
            "filter": [
                {
                    "term": {
                        "play_name": "Othello"
                    }
                }
            ]
        }
    }
}
```
> <img src="./media/image23.png" style="width:8.07986in;height:3.80208in" />}

8.  Looks like Desdemona doesn't make it (her father doesn't fare any better based on the matches returned). Let's look at a different way of searching for the same information: a proximity query. In this case, we look for the terms "Desdomenda" and "dead" within two terms of each other levering a query_string search:

```http
GET /_search
{
    "query": {
        "bool": {
            "must": [
                {
                    "query_string": {
                        "query": "\"desdemona dead\"~2",
                        "default_field": "text_entry"
                    }
                }
            ],
            "filter": [
                { "term": { "play_name": "Othello" } }
            ]
        }
    }
}
```

>
> <img src="./media/image24.png" style="width:6.61458in;height:4.37083in" />}

## Section 7: Tearing down lab resources
Back in the infra-ec2, execute the env-destroy.sh script from start to finish to tear down lab resources once you are finished.  

## Conclusion

In this lab, you installed Elasticsearch,Kibana and Metricbeats on your instance running in Amazon's Elastic Compute Cloud and created firewall rules so that you could access the kibana Console from your PC. You then saw a Metricbeats dashboard in action to show how Kibana can be used for IT monitoring. Finally, you leveraged full-text queries and the Shakespeare dataset to get hands-on experience with common search capabilities.
