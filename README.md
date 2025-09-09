 This script robustly parses a text representation of a directory structure  and creates the corresponding directories and files safely in the current working directory.

Structure Example:
```bash

my-project/
├── src/
│   ├── components/
│   │   ├── Header/
│   │   │   ├── Header.js
│   │   │   ├── Header.css
│   │   │   └── index.js
│   │   ├── Footer/
│   │   └── Navigation/
│   ├── pages/
│   │   ├── Home/
│   │   ├── About/
│   │   └── Contact/
│   ├── styles/
│   │   ├── global.css
│   │   ├── variables.css
│   │   └── mixins.css
│   ├── utils/
│   │   ├── helpers.js
│   │   └── constants.js
│   ├── assets/
│   │   ├── images/
│   │   ├── icons/
│   │   └── fonts/
│   └── services/
│       ├── api.js
│       └── auth.js
├── public/
│   ├── index.html
│   ├── favicon.ico
│   └── manifest.json
├── tests/
│   ├── unit/
│   ├── integration/
│   └── __mocks__/
├── docs/
│   ├── README.md
│   ├── CONTRIBUTING.md
│   └── api-docs/
├── config/
│   ├── webpack.config.js
│   └── env.config.js
├── .gitignore
├── package.json
├── package-lock.json
└── README.md

```

## Usage

Save your structure in a .txt file and run the commande

```bash
$ sudo chmod +x ./tree2folder.sh
$ ./tree2folder.sh structure.txt
```


