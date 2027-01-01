const fs = require('node:fs')

const workspaces_dir = process.argv[2]
const project_name = process.argv[3]

const data = fs.readFileSync(`${workspaces_dir}/${project_name}/source/package.json`, {
  encoding: 'utf-8'
})

const config = JSON.parse(data)

if(!config.ped) throw `
  Configuration not found, add it inside package.json

  eg. package.json 
  {
    ...
    "scripts": {
      "test": "node --test",
      "start": "node index"
    },
    "ped": {
      "steps": ["test", "start"]
    }
  }
`

const array = []
for(const step of config.ped.steps) {
  array.push(step)
  array.push(config.scripts[step])
}

console.log(array.join(','))