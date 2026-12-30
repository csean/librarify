class LookupsController < ApplicationController
  def show
    @barcode = Barcode.parse(params[:barcode])
    return render :invalid, status: :unprocessable_content unless @barcode

    @owned = Item.where(barcode: @barcode.ean).newest_first
    @source_name = Catalog.source_for(@barcode)::NAME
    @matcher = EditionMatcher.new(@barcode, Catalog.search(@barcode))
  rescue Catalog::Unavailable => error
    logger.warn("Lookup failed: #{error.message}")
    render :unavailable, status: :service_unavailable
  end
end
