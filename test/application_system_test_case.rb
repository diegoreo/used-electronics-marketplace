require "test_helper"

module ChromeDriverSessionCleanup
  # Verificado: la ultima linea de Capybara::Selenium::Driver::ChromeDriver#reset!
  # (execute_cdp("Storage.clearDataForOrigin", origin: "*", ...)) siempre lanza
  # Selenium::WebDriver::Error::InvalidArgumentError en Chrome reciente (158+).
  # Sin limpieza explicita, la cookie de sesion real sobrevive a reset! (comprobado
  # leyendo las cookies reales por CDP via Network.getCookies: la cookie sigue
  # presente en cada paso, solo cambia su valor). Limpiamos las cookies
  # explicitamente antes de que reset! intente su propia limpieza fallida, para
  # garantizar el aislamiento de sesion entre tests.
  def reset!
    return unless @browser

    delete_all_cookies
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError
    nil
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeDriverSessionCleanup)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]
end
