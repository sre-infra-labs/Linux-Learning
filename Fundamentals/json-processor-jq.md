# jq: JSON Processor

`jq` is a lightweight and flexible command-line JSON processor.
Think of it as `sed`, `awk`, or `grep`, but built specifically for JSON data.
It allows you to slice, filter, map, and transform structured JSON data effortlessly directly from your terminal.

```bash
echo '{"name": "Alice", "age": 30}' | jq '<filter>'
```

**Contents**

1. [Essential jq Filters](#1-essential-jq-filters)
2. [Patterns](#2-patterns)
3. [Examples: Patroni `patronictl` JSON](#3-examples-patroni-patronictl-json)

---

## 1. Essential jq Filters

### 1.1 Pretty Print (`.`)

The dot filter takes valid JSON and formats it with proper indentation and syntax highlighting.

```bash
echo '{"name": "Alice", "age": 30}' | jq '.'
```

**Related flag: `-c` (`--compact-output`)**

`-c` prints each JSON value on a single line with no indentation. The data is the same; only the formatting changes. Use it when you want one result per line, for example to feed output into `grep`, `while read`, or another tool, or when a multi-line pretty-printed object would be hard to read.

```bash
# Compact (single-line) output instead of indented output
echo '{"name": "Alice", "age": 30}' | jq -c '.'
# Output: {"name":"Alice","age":30}
```

```bash
# With .[] each item prints on its own line, so you can loop over it
echo '[{"name": "Alice"}, {"name": "Bob"}]' | jq -c '.[]'
# Output:
# {"name":"Alice"}
# {"name":"Bob"}
```

Without `-c`, the same command prints each object pretty-printed across several lines.

```bash
# Pretty print a JSON file
jq '.' path/to/file.json
```

```bash
# Pretty print a JSON file
jq '.' path/to/file.json
```

### 1.2 Extract a Field (`.key`)

Use dot notation to grab the value of a specific key.

```bash
echo '{"name": "Alice", "age": 30}' | jq '.name'
# Output: "Alice"
```

More examples:

```bash
echo '{"name": "Alice", "age": 30}' | jq '.age'
# Output: 30
```

```bash
# A key that does not exist returns null
echo '{"name": "Alice", "age": 30}' | jq '.email'
# Output: null
```

### 1.3 Extract a Field and Print Raw Output (`-r`)

`-r` (raw output) prints the string without surrounding JSON quotes.

**Related flag: `-n` (`--null-input`)**

By default, jq reads JSON from stdin and runs the filter on each value it reads. `-n` tells jq not to read input at all. It runs the filter once with the input set to `null`.

- Without `-n`, a command that does not pipe any input waits for you to type JSON or press Ctrl+D.
- With `-n`, the filter runs immediately. `$ARGS` and `--arg` values are still available, so `-n` is useful for building JSON from scratch, such as `jq -n '{name: "Alice"}'`.
- Inside the filter, the `input` and `inputs` functions can still read stdin when `-n` is set.

```bash
jq -n --arg host "db01" --arg port "5432" '$ARGS.named'
# Output:
# {
#   "host": "db01",
#   "port": "5432"
# }
```

```bash
echo '{"name": "Alice", "age": 30}' | jq -r '.name'
# Output: Alice
```

More examples:

```bash
# Without -r, strings keep their quotes
echo '{"name": "Alice", "age": 30}' | jq '.name'
# Output: "Alice"
```

```bash
# -r is useful in shell scripts, e.g. to store a value in a variable
NAME=$(echo '{"name": "Alice", "age": 30}' | jq -r '.name')
echo "$NAME"
# Output: Alice
```

### 1.4 Access Nested Objects (`.key1.key2`)

Drill down into multi-level JSON structures seamlessly.

```bash
echo '{"user": {"name": "Alice", "age": 30}}' | jq '.user.name'
# Output: "Alice"
```

```bash
echo '{"user": {"profile": {"city": "London"}}}' | jq '.user.profile.city'
# Output: "London"
```

More examples:

```bash
# Bracket syntax works for keys that contain spaces or special characters
echo '{"user": {"name": "Alice"}}' | jq '.user["name"]'
# Output: "Alice"
```

```bash
# Nested key that is missing: returns null instead of an error
echo '{"user": {"name": "Alice"}}' | jq '.user.profile.city'
# Output: null
```

### 1.5 Work with Arrays (`.[index]`)

Access specific elements by their index, or unpack an entire array using `[]`.

```bash
echo '{"users": ["Alice", "Bob", "Charlie"]}' | jq '.users[1]'
# Output: "Bob"
```

```bash
echo '["apple", "banana", "cherry"]' | jq '.[1]'
# Output: "banana"
```

More examples:

```bash
# Negative index counts from the end
echo '["apple", "banana", "cherry"]' | jq '.[-1]'
# Output: "cherry"
```

```bash
# Slice: elements from index 0 up to (not including) 2
echo '["apple", "banana", "cherry"]' | jq -c '.[0:2]'
# Output: ["apple","banana"]
```

```bash
# Unpack the whole array: one value per line
echo '["apple", "banana", "cherry"]' | jq '.[]'
# Output:
# "apple"
# "banana"
# "cherry"
```

### 1.6 Filter Data (`select()`)

Filter items in an array based on specific conditions.

```bash
echo '[{"name": "Alice", "age": 30}, {"name": "Bob", "age": 25}]' | jq '.[] | select(.age > 28)'
# Output: {"name": "Alice", "age": 30}
```

More examples:

```bash
# Equality test
echo '[{"name": "Alice", "age": 30}, {"name": "Bob", "age": 25}]' | jq '.[] | select(.name == "Bob")'
# Output: {"name": "Bob", "age": 25}
```

```bash
# Keep only the names of people who are 30 or older
echo '[{"name": "Alice", "age": 30}, {"name": "Bob", "age": 25}]' | jq -r '.[] | select(.age >= 30) | .name'
# Output: Alice
```

```bash
# Select on a string that contains a substring
echo '[{"name": "Alice"}, {"name": "Bob"}, {"name": "Alicia"}]' | jq -c '.[] | select(.name | startswith("Ali"))'
# Output:
# {"name":"Alice"}
# {"name":"Alicia"}
```

### 1.7 Run a Filter Against a File

Execute a specific expression using only the `jq` binary.

```bash
jq '.' path/to/file.json
```

More examples:

```bash
# Filter a file and keep only the results you want
jq '.[] | select(.age > 28)' path/to/file.json
```

### 1.8 Execute a Filter Stored in a Script

Put a longer filter in a `.jq` file and pass it with `--from-file`.

```bash
cat path/to/file.json | jq --from-file path/to/script.jq
```

Example `script.jq`:

```jq
# Keep adults and output only their names
.[] | select(.age >= 18) | .name
```

Run it:

```bash
cat path/to/file.json | jq -r --from-file path/to/script.jq
```

### 1.9 Pass Specific Arguments (`--arg`, `$ARGS`)

Pass values from the shell into a filter. `--arg name value` creates the variable `$name`.

```bash
cat path/to/file.json | jq --arg "name1" "value1" --arg "name2" "value2" ... '. + $ARGS.named'
```

More examples:

```bash
# Use a shell value inside the filter as $city
echo '[{"name": "Alice", "city": "London"}, {"name": "Bob", "city": "Paris"}]' \
  | jq -r --arg city "London" '.[] | select(.city == $city) | .name'
# Output: Alice
```

```bash
# Use --argjson when the value must be a number, boolean, or JSON
echo '[{"name": "Alice", "age": 30}, {"name": "Bob", "age": 25}]' \
  | jq -c --argjson min 26 '.[] | select(.age >= $min)'
# Output: {"name":"Alice","age":30}
```

```bash
# Inspect everything passed in with --arg
jq -n --arg host "db01" --arg port "5432" '$ARGS.named'
# Output:
# {
#   "host": "db01",
#   "port": "5432"
# }
```

### 1.10 Create a New JSON Object

Build a new object from fields of existing objects.

```bash
cat path/to/multiple_json_file_*.json | jq '{newKey1: .key1, newKey2: .key2.nestedKey, ...}'
```

More examples:

```bash
echo '{"first": "Alice", "address": {"city": "London"}}' | jq -c '{name: .first, city: .address.city}'
# Output: {"name":"Alice","city":"London"}
```

```bash
# Build a new object for each item in an array
echo '[{"id": 1, "user": {"name": "Alice"}}, {"id": 2, "user": {"name": "Bob"}}]' \
  | jq -c '.[] | {id: .id, name: .user.name}'
# Output:
# {"id":1,"name":"Alice"}
# {"id":2,"name":"Bob"}
```

```bash
# Use a fixed value together with extracted values
echo '{"name": "Alice"}' | jq -c '{name: .name, active: true}'
# Output: {"name":"Alice","active":true}
```

---

## 2. Patterns

Patterns combine the essential filters into reusable recipes.

### 2.1 Print Specific Array Items

Select several items by index. Separate indexes with commas.

```bash
cat path/to/file.json | jq '.[index1], .[index2], ...'
```

More examples:

```bash
echo '["apple", "banana", "cherry", "date"]' | jq '.[0], .[2]'
# Output:
# "apple"
# "cherry"
```

```bash
# Print the first and last items of an array
echo '["apple", "banana", "cherry", "date"]' | jq -c '[.[0], .[-1]]'
# Output: ["apple","date"]
```

### 2.2 Print All Array / Object Values

Unpack every element of an array, or every value of an object.

```bash
cat path/to/file.json | jq '.[]'
```

More examples:

```bash
# Values of an object
echo '{"a": 1, "b": 2, "c": 3}' | jq '.[]'
# Output:
# 1
# 2
# 3
```

```bash
# Unpack the array under a key, then pick a field from each item
echo '{"users": [{"name": "Alice"}, {"name": "Bob"}]}' | jq -r '.users[] | .name'
# Output:
# Alice
# Bob
```

```bash
# Get the keys of an object
echo '{"a": 1, "b": 2, "c": 3}' | jq -c 'keys'
# Output: ["a","b","c"]
```

### 2.3 Print Objects with a 2-Condition Filter

Combine two conditions with `and` (or `or`) inside `select()`.

```bash
cat path/to/file.json | jq '.[] | select((.key1=="value1") and .key2=="value2")'
```

More examples:

```bash
echo '[{"name": "Alice", "age": 30, "city": "London"}, {"name": "Bob", "age": 25, "city": "London"}, {"name": "Carol", "age": 40, "city": "Paris"}]' \
  | jq -c '.[] | select((.age > 26) and (.city == "London"))'
# Output: {"name":"Alice","age":30,"city":"London"}
```

```bash
# "or" condition: people in London or Paris
echo '[{"name": "Alice", "city": "London"}, {"name": "Bob", "city": "Berlin"}, {"name": "Carol", "city": "Paris"}]' \
  | jq -r '.[] | select((.city == "London") or (.city == "Paris")) | .name'
# Output:
# Alice
# Carol
```

### 2.4 Remove Specific Keys

Use `del()` to drop one or more keys from an object.

```bash
cat path/to/file.json | jq 'del(.key1, .key2, ...)'
```

More examples:

```bash
echo '{"user": "alice", "password": "secret", "role": "admin"}' | jq -c 'del(.password)'
# Output: {"user":"alice","role":"admin"}
```

```bash
# Remove a key from every object in an array
echo '[{"id": 1, "token": "x"}, {"id": 2, "token": "y"}]' | jq -c 'map(del(.token))'
# Output: [{"id":1},{"id":2}]
```

---

## 3. Examples: Patroni `patronictl` JSON

These examples use the output of `patronictl ... list -f json`, which is an array with one object per cluster member.

### 3.1 Setup

Show the cluster members as a table:

```bash
patronictl -c /etc/patroni/patroni.yml list
```

```text
root@docpg-cls1-pg1:/# patronictl -c /etc/patroni/patroni.yml list
+ Cluster: docpg-cls1 (7683910313230012283) --+-----------+----+-----------+------------------+
| Member         | Host        | Role         | State     | TL | Lag in MB | Tags             |
+----------------+-------------+--------------+-----------+----+-----------+------------------+
| docpg-cls1-pg1 | 172.18.0.11 | Leader       | running   |  1 |           |                  |
+----------------+-------------+--------------+-----------+----+-----------+------------------+
| docpg-cls1-pg2 | 172.18.0.12 | Sync Standby | streaming |  1 |         0 |                  |
+----------------+-------------+--------------+-----------+----+-----------+------------------+
| docpg-cls1-pg3 | 172.18.0.13 | Replica      | streaming |  1 |         0 | nofailover: true |
|                |             |              |           |    |           | nosync: true     |
+----------------+-------------+--------------+-----------+----+-----------+------------------+
```

Show the cluster members as JSON:

```bash
patronictl -c /etc/patroni/patroni.yml list -f json
```

```text
root@docpg-cls1-pg1:/# patronictl -c /etc/patroni/patroni.yml list -f json
[{"Cluster": "docpg-cls1", "Member": "docpg-cls1-pg1", "Host": "172.18.0.11", "Role": "Leader", "State": "running", "TL": 1}, {"Cluster": "docpg-cls1", "Member": "docpg-cls1-pg2", "Host": "172.18.0.12", "Role": "Sync Standby", "State": "streaming", "TL": 1, "Lag in MB": 0}, {"Cluster": "docpg-cls1", "Member": "docpg-cls1-pg3", "Host": "172.18.0.13", "Role": "Replica", "State": "streaming", "TL": 1, "Lag in MB": 0, "Tags": {"nofailover": true, "nosync": true}}]
```

Save the JSON output to a file (used by the examples below):

```bash
patronictl -c /etc/patroni/patroni.yml list -f json > /tmp/patronictl_output.json
```

```text
root@docpg-cls1-pg1:/# cat /tmp/patronictl_output.json
[{"Cluster": "docpg-cls1", "Member": "docpg-cls1-pg1", "Host": "172.18.0.11", "Role": "Leader", "State": "running", "TL": 1}, {"Cluster": "docpg-cls1", "Member": "docpg-cls1-pg2", "Host": "172.18.0.12", "Role": "Sync Standby", "State": "streaming", "TL": 1, "Lag in MB": 0}, {"Cluster": "docpg-cls1", "Member": "docpg-cls1-pg3", "Host": "172.18.0.13", "Role": "Replica", "State": "streaming", "TL": 1, "Lag in MB": 0, "Tags": {"nofailover": true, "nosync": true}}]
```

### 3.2 Pretty Print (`.`)

```bash
cat /tmp/patronictl_output.json | jq '.'
```

Compact one-line-per-member view:

```bash
cat /tmp/patronictl_output.json | jq -c '.[]'
```

### 3.3 Extract a Field (`.key`) and Raw Output (`-r`)

Extract all member names (with JSON quotes):

```bash
cat /tmp/patronictl_output.json | jq '.[].Member'
```

```text
# Output:
"docpg-cls1-pg1"
"docpg-cls1-pg2"
"docpg-cls1-pg3"
```

Extract all member names (without JSON quotes):

```bash
cat /tmp/patronictl_output.json | jq -r '.[].Member'
```

```text
# Output:
docpg-cls1-pg1
docpg-cls1-pg2
docpg-cls1-pg3
```

Extract the host IPs of all members:

```bash
cat /tmp/patronictl_output.json | jq -r '.[].Host'
```

```text
# Output:
172.18.0.11
172.18.0.12
172.18.0.13
```

Count the members in the cluster:

```bash
cat /tmp/patronictl_output.json | jq 'length'
# Output: 3
```

### 3.4 Access Nested Objects (`.key1.key2`)

The `Tags` field is an object, so its values can be reached with nested access:

```bash
cat /tmp/patronictl_output.json | jq '.[2].Tags.nofailover'
# Output: true
```

Use bracket syntax for the key `Lag in MB`, which contains spaces:

```bash
cat /tmp/patronictl_output.json | jq '.[1]["Lag in MB"]'
# Output: 0
```

### 3.5 Work with Arrays (`.[index]`)

Get the first member and the last member:

```bash
cat /tmp/patronictl_output.json | jq -r '.[0].Member'
# Output: docpg-cls1-pg1

cat /tmp/patronictl_output.json | jq -r '.[-1].Member'
# Output: docpg-cls1-pg3
```

Get the first two members as a compact array:

```bash
cat /tmp/patronictl_output.json | jq -c '.[0:2] | map(.Member)'
# Output: ["docpg-cls1-pg1","docpg-cls1-pg2"]
```

### 3.6 Filter Data (`select()`)

Extract the current leader (full object):

```bash
cat /tmp/patronictl_output.json | jq -r '.[] | select(.Role == "Leader")'
```

```json
# Output:
{
  "Cluster": "docpg-cls1",
  "Member": "docpg-cls1-pg1",
  "Host": "172.18.0.11",
  "Role": "Leader",
  "State": "running",
  "TL": 1
}
```

Extract the current leader's member name:

```bash
cat /tmp/patronictl_output.json | jq -r '.[] | select(.Role == "Leader") | .Member'
# Output: docpg-cls1-pg1
```

Extract the timeline (TL) of the leader:

```bash
cat /tmp/patronictl_output.json | jq -r '.[] | select(.Role == "Leader") | .TL | tonumber'
# Output: 1
```

List every member that is **not** the leader:

```bash
cat /tmp/patronictl_output.json | jq -r '.[] | select(.Role != "Leader") | .Member'
# Output:
# docpg-cls1-pg2
# docpg-cls1-pg3
```

Find members that have any tags:

```bash
cat /tmp/patronictl_output.json | jq -r '.[] | select(.Tags != null) | .Member'
# Output: docpg-cls1-pg3
```

Find members that are **nosync** (excluded from synchronous replication):

```bash
cat /tmp/patronictl_output.json | jq -r '.[] | select(.Tags.nosync == true) | .Member'
# Output: docpg-cls1-pg3
```

### 3.7 Run a Filter Against a File

```bash
jq '.' /tmp/patronictl_output.json
```

Show only the leader, read straight from the command:

```bash
patronictl -c /etc/patroni/patroni.yml list -f json | jq -r '.[] | select(.Role == "Leader") | .Member'
# Output: docpg-cls1-pg1
```

### 3.8 Use a Script File

Save this as `patroni_summary.jq`:

```jq
# One line per member: name, role, state
.[] | "\(.Member)  \(.Role)  \(.State)"
```

Run it:

```bash
jq -r --from-file patroni_summary.jq /tmp/patronictl_output.json
# Output:
# docpg-cls1-pg1  Leader  running
# docpg-cls1-pg2  Sync Standby  streaming
# docpg-cls1-pg3  Replica  streaming
```

### 3.9 Pass Arguments (`--arg`, `--argjson`)

Look up one member by name:

```bash
jq -c --arg m "docpg-cls1-pg2" '.[] | select(.Member == $m)' /tmp/patronictl_output.json
# Output: {"Cluster":"docpg-cls1","Member":"docpg-cls1-pg2","Host":"172.18.0.12","Role":"Sync Standby","State":"streaming","TL":1,"Lag in MB":0}
```

Find members whose replication lag is at most a given value:

```bash
jq -r --argjson max 0 '.[] | select(has("Lag in MB") and .["Lag in MB"] <= $max) | .Member' /tmp/patronictl_output.json
# Output:
# docpg-cls1-pg2
# docpg-cls1-pg3
```

### 3.10 Create a New JSON Object

Build a smaller object for each member:

```bash
cat /tmp/patronictl_output.json | jq -c '.[] | {member: .Member, role: .Role}'
# Output:
# {"member":"docpg-cls1-pg1","role":"Leader"}
# {"member":"docpg-cls1-pg2","role":"Sync Standby"}
# {"member":"docpg-cls1-pg3","role":"Replica"}
```

Map each member name to its role in a single object:

```bash
cat /tmp/patronictl_output.json | jq -c 'map({(.Member): .Role}) | add'
# Output: {"docpg-cls1-pg1":"Leader","docpg-cls1-pg2":"Sync Standby","docpg-cls1-pg3":"Replica"}
```

Build a tab-separated table (see also `@tsv` in the patterns section):

```bash
cat /tmp/patronictl_output.json | jq -r '.[] | [.Member, .Host, .Role] | @tsv'
# Output:
# docpg-cls1-pg1	172.18.0.11	Leader
# docpg-cls1-pg2	172.18.0.12	Sync Standby
# docpg-cls1-pg3	172.18.0.13	Replica
```

### 3.11 Patterns Applied to the Patroni JSON

Print specific members by index:

```bash
cat /tmp/patronictl_output.json | jq -r '.[0].Member, .[2].Member'
# Output:
# docpg-cls1-pg1
# docpg-cls1-pg3
```

Print every member's name, one per line:

```bash
cat /tmp/patronictl_output.json | jq -r '.[] | .Member'
```

Show each member's replication lag, using `// ` as a fallback for the leader, which has no lag value:

```bash
cat /tmp/patronictl_output.json | jq -r '.[] | "\(.Member): lag \(.["Lag in MB"] // "n/a")"'
# Output:
# docpg-cls1-pg1: lag n/a
# docpg-cls1-pg2: lag 0
# docpg-cls1-pg3: lag 0
```

Members that are streaming **and** on timeline 1:

```bash
cat /tmp/patronictl_output.json | jq -r '.[] | select((.State == "streaming") and (.TL == 1)) | .Member'
# Output:
# docpg-cls1-pg2
# docpg-cls1-pg3
```

Check that every member is healthy (running or streaming):

```bash
cat /tmp/patronictl_output.json | jq 'map(.State) | all(. == "running" or . == "streaming")'
# Output: true
```

Print the members as a CSV line:

```bash
cat /tmp/patronictl_output.json | jq -r '.[] | [.Member, .Role, .State] | @csv'
# Output:
# "docpg-cls1-pg1","Leader","running"
# "docpg-cls1-pg2","Sync Standby","streaming"
# "docpg-cls1-pg3","Replica","streaming"
```

Remove the `Cluster` key from every member:

```bash
cat /tmp/patronictl_output.json | jq -c 'map(del(.Cluster))'
# Output: [{"Member":"docpg-cls1-pg1","Host":"172.18.0.11","Role":"Leader","State":"running","TL":1}, ...]
```

Sort members so that the leader comes first, then print the names:

```bash
cat /tmp/patronictl_output.json | jq -r 'sort_by(.Role != "Leader") | .[] | .Member'
# Output:
# docpg-cls1-pg1
# docpg-cls1-pg2
# docpg-cls1-pg3
```
