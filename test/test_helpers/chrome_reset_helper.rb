# Chrome 158 stopped accepting "*" as a storage origin, which Capybara 3.40.0
# sends on every reset (teamcapybara/capybara#2865). Delete this file once a
# Capybara release fixes it.
module ChromeResetHelper
  private
    def execute_cdp(command, params = {})
      if command == "Storage.clearDataForOrigin" && params[:origin] == "*"
        super "Network.clearBrowserCookies"
        super command, origin: Capybara.current_session.server.base_url, storageTypes: "local_storage"
      else
        super
      end
    end
end

Capybara::Selenium::Driver::ChromeDriver.prepend ChromeResetHelper
