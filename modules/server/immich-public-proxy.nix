{ ... }:
{
  services.immich-public-proxy = {
    enable = true;
    immichUrl = "https://immich.v3nco.dev";
    port = 3820;
    upload = {
      enable = true;
      port = 8329;
    };
    settings = {
      ipp = {
        allowDownload = 1;
        upload.maxFilesize = 1000;
        gallery = {
          showDescription = true;
          showExpiryDate = true;
          groupByDate = "day";
        };
        showMetadata = {
          description.caption = true;
          description.sidebar = true;
          location.gps = true;
          exif = {
            dateTimeOriginal = true;
            timeZone = true;
            exposureTime= = true;
            iso = true;
            fNumber = true;
            focalLength = true;
          };
        };
      };
    };
    publicBaseUrl = "https://photos.esther.tf";
  };
}
