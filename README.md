# ShiftCare CLI Challenge

## Setup

```bash
bundle install
chmod +x bin/cli.rb

Search clients by name (default field: full_name)
./bin/cli.rb search --query=Michael

Search by email instead of name:
./bin/cli.rb search --field=email --query=gmail.com

Use a different JSON file:
./bin/cli.rb search --file=data/custom_clients.json --query=Brown


Find duplicates by email
./bin/cli.rb duplicates

With custom file:
./bin/cli.rb duplicates --file=data/clients.json


```
