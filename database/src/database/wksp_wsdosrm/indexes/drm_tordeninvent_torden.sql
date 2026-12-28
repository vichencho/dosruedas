create index wksp_wsdosrm.drm_tordeninvent_torden on
    wksp_wsdosrm.drm_tordeninvent (
        ordeninvent_torden
    );


-- sqlcl_snapshot {"hash":"401b868600ed559f5a4ee35bacb553726af7575b","type":"INDEX","name":"DRM_TORDENINVENT_TORDEN","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_TORDENINVENT_TORDEN</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TORDENINVENT</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDENINVENT_TORDEN</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}