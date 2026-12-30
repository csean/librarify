class ItemsController < ApplicationController
  def index
    @items = Item.newest_first
  end

  def new
    @item = Item.new(barcode: params[:barcode], media_type: params[:media_type].presence || "book")
  end

  def create
    @item = Item.new(item_params)

    if @item.save
      redirect_to root_path, notice: "Added #{@item.title} to your shelf."
    else
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    item = Item.find(params[:id])
    item.destroy!
    redirect_to root_path, notice: "Removed #{item.title} from your shelf.", status: :see_other
  end

  private

  def item_params
    params.expect(item: %i[
      media_type title creator barcode format publisher released country cover_url source source_id
    ])
  end
end
