# Deploy OpenCode on Pergola

[Pergola](https://docs.pergola.cloud/docs/overview) is a deployment and runtime platform for web and server applications, a high-availability cluster with auto-scaling, failover handling, fully managed TLS certificates and much more.

[OpenCode](https://github.com/anomalyco/opencode) is an open-source AI coding agent. Its server comes with a web UI, so you can chat with the agent in your browser while it reads and edits your code, runs commands in a terminal and works with git. OpenCode works with many model providers.

You can deploy your personal isolated OpenCode instance on Pergola in a matter of minutes, just follow the steps below.

---
## Deployment Steps

If you do not have a Pergola account yet, signup here: https://console.pergola.cloud

You can use the [CLI](https://get.pergo.la/cli) as described below, or follow the same steps in the [web UI](https://console.pergola.cloud).

### 1. Create your Project

```sh
# Generate a unique project ID
PROJECT_ID="my-opencode-$(openssl rand -hex 2)"

pergola create project $PROJECT_ID \
  --git-url https://github.com/datasophie/opencode-pergola.git \
  --display-name "My OpenCode"
```

---
### 2. Push Build
Push the build, it will run in the background:
```sh
pergola push build -p $PROJECT_ID
```
This may take a few minutes, but you can proceed with the next steps.

---
### 3. Create a Stage
This will be your personal OpenCode environment:
```sh
pergola create stage dev -p $PROJECT_ID --type dev
```
You can create as many Stages as you wish. Each Stage is a separate OpenCode instance with its own workspace, see [More instances](#more-instances).

---
### 4. Set environment variable `OPENCODE_PASSWORD`
This password protects OpenCode, which is reachable via a public URL. You enter it in the browser to sign in.
Generate a random secret and bind it to your Stage:
```sh
# Generate a random password
OPENCODE_PASSWORD=$(openssl rand -hex 32)

# Bind the password to the stage
pergola add config-data default -p $PROJECT_ID -s dev \
  --env OPENCODE_PASSWORD=$OPENCODE_PASSWORD

# Show the password
echo "your OPENCODE_PASSWORD: $OPENCODE_PASSWORD"
# or retrieve it anytime from Pergola
pergola list config-data -p $PROJECT_ID -s dev default --with-values
```

---
### 5. Push Release once Build is ready
```sh
# Check if your build is ready
pergola list builds -p $PROJECT_ID

# Once ready, push a new release with the latest build and your configuration
pergola push release -p $PROJECT_ID -s dev -b main_b1 -c default

# Get URL of the just deployed OpenCode
pergola list components -p $PROJECT_ID -s dev
```

👍 The part on Pergola is done. Now you can finish the setup of OpenCode itself.

---
### 6. Sign in and connect your model provider
Open the URL Pergola has provided above and click **Use password**. Keep the server address as it is and enter your `OPENCODE_PASSWORD`.

Then open **Settings**, go to **Providers**, choose your provider and enter its API key or sign in with it. OpenCode stores the credential on the persistent storage of this Stage.

---
### 7. Add a project
Clone a repository into the persistent home directory:
```sh
pergola exec opencode -p $PROJECT_ID -s dev -- git clone https://github.com/<you>/<repo>.git /home/opencode/<repo>
```
For a private repository, use a URL with an access token, or bash into the Stage and set up git credentials there.

In the web UI, click **Add project**, select the `<repo>` folder and start a session.

🚀 **That's it! Your OpenCode is live at the URL Pergola has provided above.**

---
## Operate

You can `bash` into your environment:
```sh
pergola exec opencode -p $PROJECT_ID -s dev -- bash
```

or follow the logs:
```sh
pergola logs component opencode -p $PROJECT_ID -s dev
```

**Any command you run is executed seamlessly *inside* the Stage, not on your local machine.**

---

### More instances

Every Stage is one OpenCode instance with its own URL, password, provider keys, projects and sessions. Create one Stage per repository, per task or per developer. For example, a Stage for a long refactoring keeps running while you work with your base instance on other code.

To add another instance, create a Stage, bind a password and release it:
```sh
pergola create stage refactor -p $PROJECT_ID --type dev

pergola add config-data default -p $PROJECT_ID -s refactor \
  --env OPENCODE_PASSWORD=$(openssl rand -hex 32)

pergola push release -p $PROJECT_ID -s refactor -b main_b1 -c default

# Show the password of the new instance and its URL
pergola list config-data -p $PROJECT_ID -s refactor default --with-values
pergola list components -p $PROJECT_ID -s refactor
```
Then follow steps 6 and 7 with `-s refactor`. The new instance does not share anything with your other Stages, so connect your provider there as well.

---

### Configuration options

The [pergola.yaml](pergola.yaml) maps one persistent storage, so a restart does not delete your data:

| Path | Content |
|---|---|
| `/home/opencode` | Your cloned repositories, and the OpenCode database in `.local/share/opencode` with sessions, settings and provider credentials |

You can manage the following configuration data on Pergola:

| Key | Description | Default |
|---|---|---|
| `OPENCODE_PASSWORD` | Password to sign in to OpenCode. The username is always `opencode` | *(none)* must be set before first Release |

Re-release (with same Build) after changing any of the configuration data keys above. See [Pergola Stage Configuration](https://docs.pergola.cloud/docs/reference/configurations) for further details.

Run a single instance per Stage, because the database and your repositories are on the persistent storage.

Anyone with your password has full access to the agent, its terminal and your repositories. They can also read your provider API keys through the OpenCode API. Changing the password signs out every browser.

---
### Runtime dependencies

The agent runs its commands inside this container as the unprivileged user `opencode`. The image comes with bash, git, ripgrep and curl. The container filesystem is ephemeral - every restart wipes manual installs or changes outside `/home/opencode`. For persistent dependencies or further customisations, such as pinning another OpenCode version, fork this repository, modify the [Dockerfile](Dockerfile) and point your [Pergola Project](https://docs.pergola.cloud/docs/reference/projects) to your new repository.

## Contributing

Pull requests are always welcome! Thank you.
