# Personal Bash Services

## Description

Bash utility for controlling services

## Configuration

### 1. Declare environment variable

```bash
SERVICE_DIR={PATH TO YOUR SERVICE DIRECTORY}
```

<pre>
${SERVICE_DIR}
  ├ selenium/
  ├ jmeter/
  ├ ...
  └ logs/
</pre>

### 2. Add to PATH

```bash
PATH=$PATH:{PATH TO THIS WORKING DIR}
```

### 3. For built-in services

Need to install built-in services and add their CLIs to PATH environment variable

#### SVN

① CLIs

* svn
* svnserve
* svnadmin
* svnlook

② Steps

■ Make repository


```bash
REPOS_PATH=$HOME/.svnrepos
mkdir $REPOS_PATH
svnadmin create $REPOS_PATH
```

■ [Configuration](http://subversion.apache.org/quick-start)