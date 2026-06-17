Elasticsearch::Model.client = Elasticsearch::Client.new(
  host: "https://localhost:9200",
  user: "elastic",
  password: "mypass123",
  transport_options: { ssl: { verify: false } }, # self-signed cert
  log: true
)
