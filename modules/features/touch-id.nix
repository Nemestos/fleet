{
  # Also lets a process without a terminal, such as a coding agent, request
  # sudo: the fingerprint prompt is the approval.
  den.aspects.touch-id.darwin.security.pam.services.sudo_local.touchIdAuth = true;
}
