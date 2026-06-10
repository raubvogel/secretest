# secretest
Example of using secrets in docker compose

This is a quick example of how to create and use secrets in docker.
A lot of docker images expect configuration variables to be passed and 
enviornmental variables. 
That is a *convenient* way to create a generic image for, say, a database
server: you can pass the database name, user, password, and even encryption
settings.
Problem with this is it exposes passwords and other sensitive info to 
anyone who has access to the docker server.

Docker offers [docker secrets](https://docs.docker.com/engine/swarm/secrets/)
as a way to address that in both a 
[docker swarm](https://docs.docker.com/engine/swarm/)
and with containers
managed using [docker compose](https://docs.docker.com/compose/), but not 
plain old docker. 
I do not know who came with that first, but something similar in principle is
also available in kubernetes.

If you are running docker swarms, you are dealing with clusters of worker
nodes running many containers in a ver kubernetsy way. You probably know
how to do this already. Now, if you are just running a local container
or a collection of them (say, a website backed by a database), this may
give you ideas to make your deployment more secure. 

I tried to make this as spartan as possible so we only focus on 
- Creating secrets
- Adding secrets to service (the container)
- Use secrets by adding them to files.


## Using this 

After you copied the repo, you need to create 

```bash
mkdir secrets
```
and populate the `secrets` directory. 
In this example, the secret is a plaintext string; you could have something
encrypted such as a ssh key instead. 

If you do not like the filename,
change it. 
```bash
echo "we will attack under the cover of daylight" > secrets/message.secret
```

In the `docker-compose.yaml` there is a single secret, `message`, defined,
which just reads the contents of the file we just created. You can have as many as you want, but only one secret per file.
If you changed the filename, make sure it is also changed here.

```bash
secrets:
  message:
    file: ./secrets/message.secret
```

The file `docker-entrypoint.sh` is used to access the secret and do something
with it. When the `secretbox` service starts, it copies the `message` secret to `/run/secrets/message`:

```bash
raub@dockerbox:/home/raub/dev/secretest$ docker compose exec secretbox cat cat /run/secrets/message
we will attack under the cover of daylight
raub@dockerbox:/home/raub/dev/secretest$
```

which can be accessed by any script/program running in that service, including
file `docker-entrypoint.sh`. This script reads `/run/secrets/message` and 

- Creates a file containing that string
- Edits another file, script `show_message.sh`, replacing a placeholder string
  with the `message` using `sed`. This is actually a great way to edit a 
  config file if you ensured it has convenient placeholder strings.

```bash
raub@dockerbox:/home/raub/dev/secretest$ docker compose exec secretbox cat /tmp/show_message.sh
#! /bin/ash

MESSAGE="we will attack under the cover of daylight"

echo "The secret message of the day is $MESSAGE"
raub@dockerbox:/home/raub/dev/secretest$
```

Now, `docker-entrypoint.sh` makes a copy of `show_message.sh` and then edits it.
The reason is that this avoid changing the original file that was passed
as a volume when the service started. This also could be expanded to have
`docker-entrypoint.sh` change the ownership and permissions of the file.
