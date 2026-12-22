# == Class: nslcd::config
#
# Manages the nslcd server configuration file
#
class nslcd::config inherits nslcd
{
  # Used by the template
  $bindpw = $nslcd::ldap_bindpw ? {
    Sensitive => $nslcd::ldap_bindpw.unwrap,
    default   => $nslcd::ldap_bindpw,
  }

  $rendered = template('nslcd/nslcd.erb')

  # The whole content is sensitive as soon as the password is
  $content = $nslcd::ldap_bindpw ? {
    Sensitive => Sensitive($rendered),
    default   => $rendered,
  }

  file
  {
    $nslcd::config:
      ensure    => file,
      owner     => $nslcd::config_user,
      group     => $nslcd::config_group,
      mode      => $nslcd::config_mode,
      show_diff => $nslcd::config_show_diff,
      content   => $content,
  }
}
