create index wksp_wsdosrm.hao_torden_sede_i6 on
    wksp_wsdosrm.hao_torden (
        orden_tsede
    );


-- sqlcl_snapshot {"hash":"1f55370d15341a395dc45db4a9505369ac66872d","type":"INDEX","name":"HAO_TORDEN_SEDE_I6","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>HAO_TORDEN_SEDE_I6</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>HAO_TORDEN</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDEN_TSEDE</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}