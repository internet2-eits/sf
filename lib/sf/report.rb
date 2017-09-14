class Sf::Report
  include Sf::Base

  def self.eduroam_subscribers
    rpt_url = "#{ENV['SF_RPT_BASE_URL']}/#{ENV['SF_RPT_EDUROAM_SUBSCRIBERS']}?includeDetails=true"
    result = Sf.client.get(rpt_url)
    report = {}
    if content = result.body 
      # data, error, meta
      data_rows = content.factMap["T!T"]["rows"]
      rpt_metadata = content.reportMetadata
      report[:meta] = {
        name: rpt_metadata.name,
        columns: rpt_metadata.detailColumns,
        count: data_rows.size,
        id: rpt_metadata.id,
      } 		
      report[:data] = data_rows_to_hash(data_rows, report[:meta]) 
      report[:error] = {}
    else
      report[:data] = []
      report[:meta] = {}
      report[:error] = {err: "Error"}
    end
    report
  end

  private

  def self.data_rows_to_hash(data_rows, meta)
    columns = meta[:columns]
    data_rows.map do |row|
      item = {}
      0.upto(columns.size - 1) do |i|
        item[columns[i]] = row.dataCells[i].label
      end
      item
    end
  end
end
