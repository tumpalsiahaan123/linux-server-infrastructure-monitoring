CREATE TABLE IF NOT EXISTS assets (
    id          SERIAL PRIMARY KEY,
    hostname    VARCHAR(64)  NOT NULL UNIQUE,
    ip_address  INET         NOT NULL,
    role        VARCHAR(32)  NOT NULL,
    environment VARCHAR(16)  NOT NULL DEFAULT 'lab',
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

INSERT INTO assets (hostname, ip_address, role) VALUES
    ('tumpal-vm',  '192.168.220.128', 'docker-host'),
    ('gw-nat',     '192.168.220.2',   'gateway'),
    ('win-client', '192.168.220.1',   'admin-workstation')
ON CONFLICT (hostname) DO NOTHING;
