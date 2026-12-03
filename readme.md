# Accounts to test the application

## Admin Account:
username = bob, password = bobpass

## Student Accounts (Unassigned to a Group)
username = "20240019", password = "kevinpass"

username = "20240020", password = "ashleypass"

username = "20240021", password = "joeypass"

username = "20240022", password = "michellepass"

username = "20240023", password = "tyrellpass"

username = "20240024", password = "nadiapass"

username = "20240025", password = "jeromepass"

username = "20240026", password = "vanessapass"

username = "20240027", password = "christopherpass"

username = "20240028", password = "melissapass"

username = "20240029", password = "devonpass"

username = "20240030", password = "sherissepass"

username = "20240031", password = "darrenpass"

## Group 1 (NexoraTech) Student Accounts
username = "20240001", password = "aidenpass"

username = "20240002", password = "kareempass"

username = "20240003", password = "joshuapass"

## Group 2 (QuantumSoft) Student Accounts
username = "20240004", password = "danielpass"

username = "20240005", password = "samanthapass"

username = "20240006", password = "aaliyahpass"

## Group 3 (ByteForge) Student Accounts
username = "20240007", password = "leahpass"

username = "20240008", password = "naomipass"

username = "20240009", password = "ryanpass"

## Group 4 (CyberNova) Student Accounts
username = "20240010", password = "dariuspass"

username = "20240011", password = "marcuspass"

username = "20240012", password = "andrepass"

## Group 5 (InnovateTech) Student Accounts
username = "20240013", password = "keishapass"

username = "20240014", password = "triciapass"

username = "20240015", password = "anilpass"

## Group 6 (CloudSystems) Student Accounts
username = "20240016", password = "ravipass"

username = "20240017", password = "janellepass"

username = "20240018", password = "shawnpass"

# UML CLASS DIAGRAM

<img width="3666" height="3036" alt="Procurement Simulator Class Diagram" src="https://github.com/user-attachments/assets/8272071a-363a-43ed-b5a4-d95526ef5db9" />


![Tests](https://github.com/uwidcit/flaskmvc/actions/workflows/dev.yml/badge.svg)

# Flask MVC Template
A template for flask applications structured in the Model View Controller pattern [Demo](https://dcit-flaskmvc.herokuapp.com/). [Postman Collection](https://documenter.getpostman.com/view/583570/2s83zcTnEJ)


# Dependencies
* Python3/pip3
* Packages listed in requirements.txt

# Installing Dependencies
```bash
$ pip install -r requirements.txt
```

# Configuration Management


Configuration information such as the database url/port, credentials, API keys etc are to be supplied to the application. However, it is bad practice to stage production information in publicly visible repositories.
Instead, all config is provided by a config file or via [environment variables](https://linuxize.com/post/how-to-set-and-list-environment-variables-in-linux/).

# In Development

When running the project in a development environment (such as gitpod) the app is configured via default_config.py file in the App folder. By default, the config for development uses a sqlite database.

default_config.py
```python
SQLALCHEMY_DATABASE_URI = "sqlite:///temp-database.db"
SECRET_KEY = "secret key"
JWT_ACCESS_TOKEN_EXPIRES = 7
ENV = "DEVELOPMENT"
```

These values would be imported and added to the app in load_config() function in config.py

config.py
```python
# must be updated to inlude addtional secrets/ api keys & use a gitignored custom-config file instad
def load_config():
    config = {'ENV': os.environ.get('ENV', 'DEVELOPMENT')}
    delta = 7
    if config['ENV'] == "DEVELOPMENT":
        from .default_config import JWT_ACCESS_TOKEN_EXPIRES, SQLALCHEMY_DATABASE_URI, SECRET_KEY
        config['SQLALCHEMY_DATABASE_URI'] = SQLALCHEMY_DATABASE_URI
        config['SECRET_KEY'] = SECRET_KEY
        delta = JWT_ACCESS_TOKEN_EXPIRES
...
```

# In Production

## Azure

### Preparation
Choose a region (West US 2 or 3, as before), check your VM quota, and create an SSH key pair. Azure logins to Linux VMs use a key, which is a more secure replacement for a password. The public half goes into the template. The private half never leaves your computer.

### Network (VNet and subnets)
The VNet is your private address space (10.0.0.0/16). Subnets split it into a web room and a database room, and each VM lives in one. Separate rooms let you set different rules for each.

### NSGs (firewalls)
An NSG is a list of "allow or deny" rules for traffic. The web room accepts the internet on ports 80 and 443 and SSH only from your IP. The database room accepts only the web room, on port 5432. Even if someone found your database server's address, the lock would stop them.

### Key Vault
This is a locked store for passwords and keys. We create the vault and put in the DB password, SECRET_KEY and JWT key. The VMs get a managed identity, which is like a badge Azure gives them. We then give that badge permission to read secrets (the role is "Key Vault Secrets User"). No password is ever typed onto a VM, and no password is in the image or the repo.

Two things to know up front:

Your deployment account needs permission to create role assignments (Owner or User Access Administrator). Student subscriptions sometimes lack this, so we'll check early.
Deleted vaults keep their name reserved for a while ("soft delete"). If you tear down and redeploy, you'll need to purge the old one or use a new name.

The secret values reach the template once, as securestring parameters, to seed the vault.

### Database VM
A VM with a private IP only and no public address. Its startup script installs PostgreSQL, restricts it to the web room, and fetches the DB password from Key Vault to create your database and user. Think of it as a locked room with one door.

### Docker
Why Docker: your app needs Python 3.x, specific packages and a start command. A Dockerfile is a recipe that captures all of that.
Image vs. container: the recipe builds an image (a frozen snapshot), and running it creates a container (a live instance). It's like a cake mold versus the cakes.
Why it helps here: the VM only needs Docker installed. You don't install Python or fight dependency versions on the server, and if the app breaks you throw the container away and start a new one.

### Web VM
A VM with a public IP and a DNS name. Cloud-init installs Docker and nginx, and a small startup script uses the VM's badge to read secrets from Key Vault. It writes them to a root-only file and starts the container with them. The password exists only in the vault and in the running container's memory.

### Load the data
Run flask init once inside the container to create your tables and load the JSON data into the VM's PostgreSQL. The old warning applies: drop_all() wipes the User table, so run this only on a fresh database.

### nginx and HTTPS
Gunicorn is good at running Python but not at facing the internet. nginx stands in front, accepts the public traffic, and forwards it to the container. Certbot gets a free HTTPS certificate for your *.cloudapp.azure.com name.

### Hardening and operations
Password SSH login off, automatic security updates on, a scheduled database backup, and a Key Vault firewall that only allows your subnets (using a service endpoint, which is free).

### Stretch
Azure Container Registry (so the image is built once and pulled by VMs instead of built on them), a second web VM behind a load balancer, and Bastion.

## Render

When deploying your application to production/staging you must pass
in configuration information via environment tab of your render project's dashboard.

![perms](./images/fig1.png)

### Flask Commands

wsgi.py is a utility script for performing various tasks related to the project. You can use it to import and test any code in the project. 
You just need create a manager command function, for example:

```python
# inside wsgi.py

user_cli = AppGroup('user', help='User object commands')

@user_cli.cli.command("create-user")
@click.argument("username")
@click.argument("password")
def create_user_command(username, password):
    create_user(username, password)
    print(f'{username} created!')

app.cli.add_command(user_cli) # add the group to the cli

```

Then execute the command invoking with flask cli with command name and the relevant parameters

```bash
$ flask user create bob bobpass
```


### Running the Project

_For development run the serve command (what you execute):_
```bash
$ flask run
```

_For production using gunicorn (what the production server executes):_
```bash
$ gunicorn wsgi:app
```

### Deploying
You can deploy your version of this app to render by clicking on the "Deploy to Render" link above.

# Database Management

## Initializing the Database
When connecting the project to a fresh empty database ensure the appropriate configuration is set then file then run the following command. This must also be executed once when running the app on heroku by opening the heroku console, executing bash and running the command in the dyno.

```bash
$ flask init
```

## Database Migrations
If changes to the models are made, the database must be'migrated' so that it can be synced with the new models.
Then execute following commands using manage.py. More info [here](https://flask-migrate.readthedocs.io/en/latest/)

```bash
$ flask db init
$ flask db migrate
$ flask db upgrade
$ flask db --help
```

# Testing

## Unit & Integration
Unit and Integration tests are created in the App/test. You can then create commands to run them. Look at the unit test command in wsgi.py for example

```python
@test.command("user", help="Run User tests")
@click.argument("type", default="all")
def user_tests_command(type):
    if type == "unit":
        sys.exit(pytest.main(["-k", "UserUnitTests"]))
    elif type == "int":
        sys.exit(pytest.main(["-k", "UserIntegrationTests"]))
    else:
        sys.exit(pytest.main(["-k", "User"]))
```

You can then execute all user tests as follows

```bash
$ flask test user
```

You can also supply "unit" or "int" at the end of the comand to execute only unit or integration tests.

You can run all application tests with the following command

```bash
$ pytest
```

## Test Coverage

You can generate a report on your test coverage via the following command

```bash
$ coverage report
```

You can also generate a detailed html report in a directory named htmlcov with the following comand

```bash
$ coverage html
```

# Troubleshooting

## Views 404ing

If your newly created views are returning 404 ensure that they are added to the list in main.py.

```python
from App.views import (
    user_views,
    index_views
)

# New views must be imported and added to this list
views = [
    user_views,
    index_views
]
```

## Cannot Update Workflow file

If you are running into errors in gitpod when updateding your github actions file, ensure your [github permissions](https://gitpod.io/integrations) in gitpod has workflow enabled ![perms](./images/gitperms.png)

## Database Issues

If you are adding models you may need to migrate the database with the commands given in the previous database migration section. Alternateively you can delete you database file.

## ssh-keygen missing in PowerShell

Problem: Windows having no OpenSSH client on its PATH.
Fix: Use Git Bash instead and generated the procsim_key Ed25519 key pair in ~/.ssh/.

## az login blocked by MFA (AADSTS50076)

Problem: Your tenant requires multi-factor sign-in, and a plain az login can't complete it.
Fix: az login --tenant <tenant id>, or --use-device-code, so the browser MFA step could finish.

## RoleDefinitionDoesNotExist on the role assignments

Problem: The Key Vault Secrets User role ID typed from memory is wrong.
Fix: Look up the real ID with az role definition list --name "Key Vault Secrets User", and put it in the template.

## VaultAlreadyExists

Problem: The soft-deleted Key Vault <name> from the previous deployment that was deleted, is soft deleted and still holds that name.
Fix: Purge it with az keyvault purge.

## Container crash loop: zope.interface missing

Problem: docker ps showed Restarting (3). The logs showed DistributionNotFound for zope.interface. Gunicorn's gevent worker needs it, and it wasn't in requirements.txt.
Fix: Editing the file on the VM didn't last, because deploy-app.sh resets that folder to match Git. The fix had to go in the repo. Unpinned lines also didn't work, because they installed newer versions that failed. Pinning zope.interface==6.4.post2 and zope.event==5.0, then running deploy-app.sh, worked.

## Wrong PostgreSQL driver

Problem: SQLAlchemy 2.1 defaults postgresql:// URLs to a different driver (psycopg v3) than the one installed.
Fix: Pin SQLAlchemy==2.0.58.
