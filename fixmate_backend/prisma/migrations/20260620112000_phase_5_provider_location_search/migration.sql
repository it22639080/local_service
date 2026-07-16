CREATE EXTENSION IF NOT EXISTS postgis;

ALTER TABLE "ProviderProfile"
  ADD COLUMN "isAvailable" BOOLEAN NOT NULL DEFAULT true;

ALTER TABLE "ProviderProfile"
  ADD COLUMN "location" geography(Point, 4326)
  GENERATED ALWAYS AS (
    CASE
      WHEN "latitude" IS NOT NULL AND "longitude" IS NOT NULL
      THEN ST_SetSRID(ST_MakePoint("longitude"::double precision, "latitude"::double precision), 4326)::geography
      ELSE NULL
    END
  ) STORED;

CREATE INDEX "ProviderProfile_isAvailable_idx" ON "ProviderProfile"("isAvailable");
CREATE INDEX "ProviderProfile_location_gist_idx" ON "ProviderProfile" USING GIST ("location");
