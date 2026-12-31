{
  den.hosts = {
    aarch64-darwin.macbook = {
      hostName = "MacBook-Pro-de-Leo";
      users.nemestos.uid = 501;
    };
    x86_64-linux.tower = {
      hostName = "nemestos-tower";
      users.nemestos = { };
    };
  };
}
