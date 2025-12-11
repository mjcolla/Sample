{* Secondary = manually curated pids (hardcoded). *}
{if $data.recommended_pids|count lt 4}
  {$data.log[] = "Begin backfill from manually input PIDs."}

  {* Hardcoded product IDs - replace form field lookup *}
  {$manual_product_ids = ['9354233478', '2725731485', '27843467', '2348324728', '463454242', '18834715']}

  {* backfill from manual inputs *}
  {if not empty($manual_product_ids)}
    {foreach $manual_product_ids as $pid}
      {if $data.recommended_pids|count gte 4}{break}{/if}
      {$pid = $pid|replace:'"':''}
      {$data.log[] = "Manual backfill rec for PID: {$pid}"}
      {if not in_array($pid, $data.recommended_pids|default:[])}
        {$data.get_supplement_records.key = 'threads_feed'}
        {$data.get_supplement_records.query.productID = $pid}
        {$data.get_supplement_records.limit = 1}
        {$data.get_supplement_records.sort = []}
        {$data.get_supplement_records.cacheMinutes = 25}
        {$data.get_supplement_records.data = $utils->getSupplementRecords($data.get_supplement_records.key, $data.get_supplement_records.query, $data.get_supplement_records.limit, $data.get_supplement_records.sort, $data.get_supplement_records.cacheMinutes)}
        {if not empty($data.get_supplement_records.data.0)}
          {$data.recommended_pids[] = $pid}
          {$data.recomendations[] = $data.get_supplement_records.data.0}
          {$data.send_properties.manual_curated_pids[] = $pid}
        {else}
          {$data.log[] = "No data found for this PID."}
        {/if}
      {/if}
    {/foreach}
  {/if}
{/if}
