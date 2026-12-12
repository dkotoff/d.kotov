CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE station (
    station_id   BIGINT        PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    code         TEXT          NOT NULL,
    title        TEXT          NOT NULL,
    region       TEXT          NOT NULL,
    latitude     NUMERIC(9, 6) NOT NULL,
    longitude    NUMERIC(9, 6) NOT NULL,

    CONSTRAINT uq_station_code UNIQUE (code),

    -- Ограничения на широту и долготу
    CONSTRAINT ck_station_lat CHECK (latitude BETWEEN -90 AND 90),
    CONSTRAINT ck_station_lon CHECK (longitude BETWEEN -180 AND 180)
);

CREATE TABLE train_route (
    route_id       BIGINT           PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    number         TEXT             NOT NULL,
    title          TEXT             NOT NULL,
    train_type     TEXT             NOT NULL,   -- 'passenger', 'express', 'freight', 'suburban'
    base_fare      NUMERIC(12, 2)   NOT NULL,
    opened_at      DATE             NOT NULL DEFAULT CURRENT_DATE,
    is_active      BOOLEAN          NOT NULL DEFAULT TRUE,

    -- По одному маршруту могут ехать разные типы поездов
    CONSTRAINT uq_train_route_number_type UNIQUE (number, train_type),
    CONSTRAINT ck_train_route_type CHECK (train_type IN ('passenger', 'express', 'freight', 'suburban')),

    -- Ограничение на стоимость билета
    CONSTRAINT ck_train_route_fare CHECK (base_fare >= 0 AND base_fare <= 100000),

    CONSTRAINT ck_train_route_opened CHECK (opened_at >= DATE '1900-01-01')
);

CREATE TABLE passenger (
    passenger_id   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name      TEXT NOT NULL,
    email          TEXT NOT NULL,
    phone          TEXT NOT NULL,
    birth_date     DATE NOT NULL,
    fare_class     TEXT NOT NULL,   -- 'none', 'social', 'student', 'standard'
    registered_at  DATE NOT NULL DEFAULT CURRENT_DATE,

    CONSTRAINT uq_passenger_email UNIQUE (email),
    CONSTRAINT uq_passenger_phone UNIQUE (phone),
    CONSTRAINT ck_passenger_class CHECK (fare_class IN ('none', 'social', 'student', 'standard')),
    CONSTRAINT ck_passenger_birth CHECK (birth_date BETWEEN DATE '1930-01-01' AND CURRENT_DATE - INTERVAL '6 years')
);


CREATE TABLE train_trip (
    trip_id        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    route_id       BIGINT    NOT NULL,
    train_code     TEXT      NOT NULL,
    period         TSTZRANGE NOT NULL,
    capacity_limit SMALLINT  NOT NULL,
    status         TEXT      NOT NULL DEFAULT 'scheduled',

    CONSTRAINT fk_train_trip_route
        FOREIGN KEY (route_id) REFERENCES train_route (route_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT ck_train_trip_status CHECK (status IN ('scheduled', 'completed', 'cancelled')),
    CONSTRAINT ck_train_trip_capacity CHECK (capacity_limit BETWEEN 1 AND 1000),
    CONSTRAINT ck_train_trip_period
        CHECK (NOT ISEMPTY(period) AND LOWER_INC(period) AND NOT UPPER_INC(period)),
    -- Один состав не может вести два неотменённых рейса в пересекающееся время
    CONSTRAINT ex_train_trip_train_overlap
        EXCLUDE USING GIST (train_code WITH =, period WITH &&)
        WHERE (status <> 'cancelled')
);

CREATE TABLE trip_stop (
    trip_id       BIGINT      NOT NULL,
    station_id    BIGINT      NOT NULL,
    stop_order    SMALLINT    NOT NULL,
    arrival_at    TIMESTAMPTZ NULL,
    departure_at  TIMESTAMPTZ NULL,

    CONSTRAINT pk_trip_stop PRIMARY KEY (trip_id, station_id),
    CONSTRAINT uq_trip_stop_order UNIQUE (trip_id, stop_order),
    CONSTRAINT fk_trip_stop_trip
        FOREIGN KEY (trip_id) REFERENCES train_trip (trip_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_trip_stop_station
        FOREIGN KEY (station_id) REFERENCES station (station_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT ck_trip_stop_order CHECK (stop_order >= 1),
    CONSTRAINT ck_trip_stop_times CHECK (
        arrival_at IS NULL OR departure_at IS NULL OR arrival_at <= departure_at
    )
);

CREATE TABLE ticket (
    trip_id         BIGINT      NOT NULL,
    passenger_id    BIGINT      NOT NULL,
    purchased_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    ticket_status   TEXT        NOT NULL DEFAULT 'booked',
    seat_number     TEXT        NULL,
    rating          SMALLINT    NULL,

    CONSTRAINT pk_ticket PRIMARY KEY (trip_id, passenger_id),
    CONSTRAINT fk_ticket_trip
        FOREIGN KEY (trip_id) REFERENCES train_trip (trip_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_ticket_passenger
        FOREIGN KEY (passenger_id) REFERENCES passenger (passenger_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT ck_ticket_status
        CHECK (ticket_status IN ('booked', 'used', 'no_show', 'cancelled')),
    CONSTRAINT ck_ticket_rating
        CHECK (rating IS NULL OR (rating BETWEEN 1 AND 5))
);

CREATE INDEX ix_train_trip_route_id ON train_trip (route_id);
CREATE INDEX ix_trip_stop_station_id ON trip_stop (station_id);
CREATE INDEX ix_ticket_passenger_id ON ticket (passenger_id);

CREATE INDEX ix_ticket_status_rating
    ON ticket (ticket_status, rating)
    WHERE ticket_status = 'used';
