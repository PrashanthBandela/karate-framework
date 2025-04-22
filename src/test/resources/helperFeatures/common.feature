@ignore
Feature:

  Scenario:

    # Some common functions using javaScript

    * def random_string =
      """
      function(s){
      var text = "";
      var pattern = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
      for(var i=0; i<s; i++)
      text += pattern.charAt(Math.floor(Math.random() * pattern.length()));
      return text;
      }
      """
    * def dateGenerator =
      """
      function(days) {
      var date = new java.util.Date();
      var epochDate = date.getTime() + days*24*60*60*1000
      return parseInt(epochDate).toFixed(0);
      }
      """
    * def timestamp =
      """
        function() {
          var SimpleDateFormat = Java.type('java.text.SimpleDateFormat');
          var sdf = new SimpleDateFormat('yyyy-MM-dd::HH:mm:ss:SSS');
          var date = new java.util.Date();
          return sdf.format(date.getTime());
        }
      """
    * def b64encode_str =
      """
      function(str) {
      // Base64-encode `bytes`.
      // Returns bytes.
      var encoder = Java.type('java.util.Base64')
      .getUrlEncoder()
      .withoutPadding()
      var bytes = str.getBytes("UTF-8")
      return new java.lang.String(encoder.encode(bytes))
      }
      """
    * def randomUUID = function(){ return java.util.UUID.randomUUID() + '' }
    * def sleep = function(millis){ java.lang.Thread.sleep(millis) }